import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_budget_repository.dart';

class BudgetProgress {
  final Budget budget;
  final double actualExpense;
  final double percentage;

  // Proyección inteligente
  final double projectedExpense;      // Gasto proyectado al final del período
  final double projectedOverspend;    // Cuánto te pasarás (si aplica)
  final int daysElapsed;              // Días transcurridos del período
  final int totalDays;                // Días totales del período
  final int daysRemaining;            // Días restantes
  final BudgetHealthStatus healthStatus; // Estado de salud del presupuesto

  BudgetProgress({
    required this.budget,
    required this.actualExpense,
    required this.percentage,
    required this.projectedExpense,
    required this.projectedOverspend,
    required this.daysElapsed,
    required this.totalDays,
    required this.daysRemaining,
    required this.healthStatus,
  });

  /// Calcula cuánto debes reducir por día para cumplir el presupuesto
  double get dailyReductionNeeded {
    if (daysRemaining <= 0 || projectedOverspend <= 0) return 0;
    return projectedOverspend / daysRemaining;
  }

  /// Presupuesto diario ideal
  double get idealDailyBudget {
    if (totalDays <= 0) return 0;
    return budget.amountLimit / totalDays;
  }

  /// Gasto diario promedio actual
  double get actualDailySpend {
    if (daysElapsed <= 0) return 0;
    return actualExpense / daysElapsed;
  }
}

/// Estado de salud del presupuesto
enum BudgetHealthStatus {
  excellent,   // < 50% gastado, proyección OK
  onTrack,     // 50-80% gastado, proyección OK
  warning,     // 80-100% gastado O proyección pasa el límite
  critical,    // >= 100% gastado
}

class GetBudgetProgressUseCase {
  final IBudgetRepository repository;

  GetBudgetProgressUseCase(this.repository);

  Future<Either<Failure, BudgetProgress>> call(Budget budget) async {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate;

    if (budget.period == BudgetPeriod.weekly) {
      // Calcular inicio de semana (lunes)
      final daysToSubtract = now.weekday - 1;
      startDate = DateTime(now.year, now.month, now.day - daysToSubtract);
      endDate = startDate.add(const Duration(days: 6, hours: 23, minutes: 59));
    } else {
      // Mensual
      startDate = DateTime(now.year, now.month, 1);
      endDate = DateTime(now.year, now.month + 1, 0, 23, 59);
    }

    final result = await repository.getActualExpenseForCategory(
      budget.userId,
      budget.categoryId,
      startDate,
      endDate,
    );

    return result.fold((failure) => Left(failure), (actualExpense) {
      final percentage = budget.amountLimit > 0
          ? (actualExpense / budget.amountLimit)
          : 0.0;

      // Calcular proyección
      final totalDays = endDate.difference(startDate).inDays + 1;
      final daysElapsed = now.difference(startDate).inDays + 1;
      final daysRemaining = totalDays - daysElapsed;

      // Proyección: si hoy es día X y gasté Y, al final del período gastaré:
      double projectedExpense = 0;
      if (daysElapsed > 0) {
        final dailyRate = actualExpense / daysElapsed;
        projectedExpense = dailyRate * totalDays;
      }

      // Cuánto me pasaré del límite
      final projectedOverspend = projectedExpense > budget.amountLimit
          ? projectedExpense - budget.amountLimit
          : 0.0;

      // Determinar estado de salud
      final healthStatus = _calculateHealthStatus(
        percentage: percentage,
        projectedExpense: projectedExpense,
        limit: budget.amountLimit,
      );

      return Right(
        BudgetProgress(
          budget: budget,
          actualExpense: actualExpense,
          percentage: percentage,
          projectedExpense: projectedExpense,
          projectedOverspend: projectedOverspend,
          daysElapsed: daysElapsed,
          totalDays: totalDays,
          daysRemaining: daysRemaining.clamp(0, totalDays),
          healthStatus: healthStatus,
        ),
      );
    });
  }

  BudgetHealthStatus _calculateHealthStatus({
    required double percentage,
    required double projectedExpense,
    required double limit,
  }) {
    // Si ya te pasaste del 100%
    if (percentage >= 1.0) {
      return BudgetHealthStatus.critical;
    }

    // Si la proyección indica que te pasarás
    final projectedPercentage = limit > 0 ? projectedExpense / limit : 0.0;

    if (percentage >= 0.8 || projectedPercentage >= 1.0) {
      return BudgetHealthStatus.warning;
    }

    if (percentage >= 0.5) {
      return BudgetHealthStatus.onTrack;
    }

    return BudgetHealthStatus.excellent;
  }
}
