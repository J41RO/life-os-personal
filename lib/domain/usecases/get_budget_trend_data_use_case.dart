import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_transaction_repository.dart';
import '../repositories/i_category_repository.dart';
import '../../presentation/widgets/budget_trend_chart.dart';

class GetBudgetTrendDataUseCase {
  final ITransactionRepository _transactionRepository;
  final ICategoryRepository _categoryRepository;

  GetBudgetTrendDataUseCase(
    this._transactionRepository,
    this._categoryRepository,
  );

  Future<Either<Failure, BudgetTrendData>> call(Budget budget) async {
    try {
      final now = DateTime.now();
      DateTime startDate;
      DateTime endDate;
      int totalDays;

      if (budget.period == BudgetPeriod.weekly) {
        // Calcular inicio de semana (lunes)
        final daysToSubtract = now.weekday - 1;
        startDate = DateTime(now.year, now.month, now.day - daysToSubtract);
        endDate = startDate.add(const Duration(days: 6));
        totalDays = 7;
      } else {
        // Mensual
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0);
        totalDays = endDate.day;
      }

      // Obtener IDs de categoría y subcategorías
      final categoryIds = await _getCategoryAndSubcategoryIds(budget.categoryId);

      // Obtener todas las transacciones del período
      final result = await _transactionRepository.getTransactions(
        startDate: startDate,
        endDate: now, // Solo hasta hoy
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

          // Agrupar por día
          final Map<int, double> dailyTotals = {};
          for (final tx in expenses) {
            final dayOfPeriod = tx.date.difference(startDate).inDays + 1;
            dailyTotals[dayOfPeriod] = (dailyTotals[dayOfPeriod] ?? 0) + tx.amount;
          }

          // Crear lista de gastos diarios (incluir días sin gastos como 0)
          final daysElapsed = now.difference(startDate).inDays + 1;
          final dailySpending = <DailySpending>[];

          for (int day = 1; day <= daysElapsed && day <= totalDays; day++) {
            final date = startDate.add(Duration(days: day - 1));
            dailySpending.add(DailySpending(
              date: date,
              amount: dailyTotals[day] ?? 0,
            ));
          }

          return Right(BudgetTrendData(
            dailySpending: dailySpending,
            budgetLimit: budget.amountLimit,
            totalDays: totalDays,
            daysElapsed: daysElapsed.clamp(1, totalDays),
          ));
        },
      );
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  Future<List<String>> _getCategoryAndSubcategoryIds(String categoryId) async {
    final ids = <String>[categoryId];

    try {
      final result = await _categoryRepository.getCategories(CategoryType.expense);
      result.fold(
        (_) {},
        (categories) {
          for (final cat in categories) {
            if (cat.id == categoryId) {
              ids.addAll(cat.subCategories.map((s) => s.id));
              break;
            }
          }
        },
      );
    } catch (_) {}

    return ids;
  }
}
