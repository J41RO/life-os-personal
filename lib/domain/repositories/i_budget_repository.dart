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
    String budgetId,
    {int limit = 12}
  );
  Future<Either<Failure, BudgetPeriodHistory?>> getCurrentPeriodHistory(
    String budgetId,
  );
  Future<Either<Failure, void>> closePeriodAndCreateNew(String budgetId);
}
