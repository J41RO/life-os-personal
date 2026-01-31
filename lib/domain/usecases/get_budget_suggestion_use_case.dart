import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_transaction_repository.dart';
import '../repositories/i_category_repository.dart';

/// Sugerencia de presupuesto basada en historial
class BudgetSuggestion {
  final String categoryId;
  final String categoryName;
  final double averageSpending;     // Promedio de gasto
  final double minSpending;         // Mínimo histórico
  final double maxSpending;         // Máximo histórico
  final double suggestedLimit;      // Límite sugerido
  final int transactionCount;       // Cantidad de transacciones
  final int monthsAnalyzed;         // Meses analizados
  final SpendingTrend trend;        // Tendencia

  const BudgetSuggestion({
    required this.categoryId,
    required this.categoryName,
    required this.averageSpending,
    required this.minSpending,
    required this.maxSpending,
    required this.suggestedLimit,
    required this.transactionCount,
    required this.monthsAnalyzed,
    required this.trend,
  });

  /// Nivel de confianza de la sugerencia (0-100)
  int get confidenceLevel {
    if (monthsAnalyzed >= 3 && transactionCount >= 10) return 90;
    if (monthsAnalyzed >= 2 && transactionCount >= 5) return 70;
    if (monthsAnalyzed >= 1 && transactionCount >= 3) return 50;
    return 30;
  }

  /// Descripción de la confianza
  String get confidenceDescription {
    if (confidenceLevel >= 90) return 'Alta confianza';
    if (confidenceLevel >= 70) return 'Confianza media';
    if (confidenceLevel >= 50) return 'Confianza baja';
    return 'Datos insuficientes';
  }
}

enum SpendingTrend {
  increasing,  // Gasto en aumento
  stable,      // Gasto estable
  decreasing,  // Gasto en disminución
}

class GetBudgetSuggestionUseCase {
  final ITransactionRepository _transactionRepository;
  final ICategoryRepository _categoryRepository;

  GetBudgetSuggestionUseCase(
    this._transactionRepository,
    this._categoryRepository,
  );

  /// Obtiene sugerencias de presupuesto para una categoría específica
  Future<Either<Failure, BudgetSuggestion?>> call({
    required String categoryId,
    required String categoryName,
    required BudgetPeriod period,
    int monthsToAnalyze = 3,
  }) async {
    try {
      final now = DateTime.now();
      final startDate = DateTime(now.year, now.month - monthsToAnalyze, 1);

      // Obtener subcategorías de esta categoría
      final categoryIds = await _getCategoryAndSubcategoryIds(categoryId);

      // Obtener todas las transacciones del período (sin filtrar por categoría)
      final result = await _transactionRepository.getTransactions(
        startDate: startDate,
        endDate: now,
      );

      return result.fold(
        (failure) => Left(failure),
        (transactions) {
          // Filtrar solo gastos de esta categoría o sus subcategorías
          final expenses = transactions.where((t) =>
            t.type == TransactionType.expense &&
            t.categoryId != null &&
            categoryIds.contains(t.categoryId)
          ).toList();

          if (expenses.isEmpty) {
            return const Right(null);
          }

          // Agrupar por mes
          final Map<String, List<Transaction>> byMonth = {};
          for (final tx in expenses) {
            final key = '${tx.date.year}-${tx.date.month}';
            byMonth[key] = [...(byMonth[key] ?? []), tx];
          }

          // Calcular totales por mes
          final monthlyTotals = byMonth.entries.map((e) {
            return e.value.fold<double>(0, (sum, tx) => sum + tx.amount);
          }).toList();

          if (monthlyTotals.isEmpty) {
            return const Right(null);
          }

          // Estadísticas
          final average = monthlyTotals.reduce((a, b) => a + b) / monthlyTotals.length;
          final minSpend = monthlyTotals.reduce((a, b) => a < b ? a : b);
          final maxSpend = monthlyTotals.reduce((a, b) => a > b ? a : b);

          // Calcular tendencia (comparar primer y último mes)
          SpendingTrend trend = SpendingTrend.stable;
          if (monthlyTotals.length >= 2) {
            final first = monthlyTotals.first;
            final last = monthlyTotals.last;
            final changePercent = ((last - first) / first) * 100;

            if (changePercent > 15) {
              trend = SpendingTrend.increasing;
            } else if (changePercent < -15) {
              trend = SpendingTrend.decreasing;
            }
          }

          // Calcular sugerencia basada en período
          double suggestedLimit;
          if (period == BudgetPeriod.weekly) {
            // Para semanal, dividir promedio mensual entre 4
            suggestedLimit = (average / 4) * 1.1; // 10% de margen
          } else {
            // Para mensual, usar promedio con margen según tendencia
            if (trend == SpendingTrend.increasing) {
              suggestedLimit = average * 1.15; // 15% extra si está aumentando
            } else if (trend == SpendingTrend.decreasing) {
              suggestedLimit = average * 0.95; // 5% menos si está bajando
            } else {
              suggestedLimit = average * 1.05; // 5% de margen estable
            }
          }

          // Redondear a miles
          suggestedLimit = (suggestedLimit / 1000).round() * 1000;
          if (suggestedLimit < 10000) {
            suggestedLimit = (suggestedLimit / 100).round() * 100;
          }

          return Right(BudgetSuggestion(
            categoryId: categoryId,
            categoryName: categoryName,
            averageSpending: average,
            minSpending: minSpend,
            maxSpending: maxSpend,
            suggestedLimit: suggestedLimit,
            transactionCount: expenses.length,
            monthsAnalyzed: byMonth.length,
            trend: trend,
          ));
        },
      );
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  /// Obtiene los IDs de la categoría y todas sus subcategorías
  Future<List<String>> _getCategoryAndSubcategoryIds(String categoryId) async {
    final ids = <String>[categoryId];

    try {
      final result = await _categoryRepository.getCategories(CategoryType.expense);
      result.fold(
        (_) {},
        (categories) {
          // Buscar subcategorías directas
          for (final cat in categories) {
            if (cat.id == categoryId) {
              // Agregar IDs de subcategorías
              ids.addAll(cat.subCategories.map((s) => s.id));
              break;
            }
            // También verificar si la categoría seleccionada es una subcategoría
            for (final sub in cat.subCategories) {
              if (sub.id == categoryId) {
                // Es una subcategoría, solo usar su ID
                break;
              }
            }
          }
        },
      );
    } catch (_) {
      // Si falla, al menos tenemos el ID original
    }

    return ids;
  }

  /// Obtiene sugerencias para múltiples categorías
  Future<Either<Failure, List<BudgetSuggestion>>> getMultipleSuggestions({
    required List<Category> categories,
    required BudgetPeriod period,
    int monthsToAnalyze = 3,
  }) async {
    final suggestions = <BudgetSuggestion>[];

    for (final category in categories) {
      final result = await call(
        categoryId: category.id,
        categoryName: category.name,
        period: period,
        monthsToAnalyze: monthsToAnalyze,
      );

      result.fold(
        (_) {}, // Ignorar errores individuales
        (suggestion) {
          if (suggestion != null) {
            suggestions.add(suggestion);
          }
        },
      );
    }

    // Ordenar por gasto promedio descendente
    suggestions.sort((a, b) => b.averageSpending.compareTo(a.averageSpending));

    return Right(suggestions);
  }
}
