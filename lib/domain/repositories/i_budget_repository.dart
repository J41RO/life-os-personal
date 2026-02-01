import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';

abstract class IBudgetRepository {
  Future<Either<Failure, void>> setBudget(Budget budget);
  Future<Either<Failure, List<Budget>>> getBudgets(String userId);
  Future<Either<Failure, void>> deleteBudget(String budgetId);
  Future<Either<Failure, double>> getActualExpenseForCategory(
    String userId,
    String categoryId,
    DateTime startDate,
    DateTime endDate,
  );

  // Métodos para historial de períodos
  Future<Either<Failure, void>> savePeriodHistory(BudgetPeriodHistory history);
  Future<Either<Failure, List<BudgetPeriodHistory>>> getPeriodHistory(
    String budgetId, {
    int limit = 12,
  });
  Future<Either<Failure, BudgetPeriodHistory?>> getCurrentPeriodHistory(
    String budgetId,
  );
  Future<Either<Failure, void>> closePeriodAndCreateNew(String budgetId);

  /// Genera historial retroactivo (hasta 6 meses atrás) para un presupuesto
  /// basado en transacciones existentes de esa categoría.
  Future<Either<Failure, List<BudgetPeriodHistory>>> generateHistoricalPeriods(
    String budgetId,
  );

  /// Cierra automáticamente los períodos vencidos y crea el período actual
  /// Debe llamarse al cargar los presupuestos para mantener el historial actualizado
  Future<Either<Failure, void>> closeExpiredPeriodsAndEnsureCurrent(
    Budget budget,
  );

  /// Obtiene las transacciones que afectan un presupuesto en el período actual
  /// Incluye transacciones de la categoría principal y todas sus subcategorías
  Future<Either<Failure, List<Transaction>>> getBudgetTransactions(
    Budget budget,
    DateTime startDate,
    DateTime endDate,
  );
}
