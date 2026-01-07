import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/budget_entity.dart';

/// Repository interface for managing budgets.
abstract class BudgetRepository {
  /// Creates a new budget.
  Future<Either<Failure, BudgetEntity>> createBudget(BudgetEntity budget);

  /// Retrieves a list of budgets for a specific month and year.
  Future<Either<Failure, List<BudgetEntity>>> getMonthlyBudgets({
    required int userId,
    required int year,
    required int month,
  });

  /// Retrieves a specific budget for a category in a given month.
  Future<Either<Failure, BudgetEntity?>> getBudgetByCategory({
    required int userId,
    required int categoryId,
    required int year,
    required int month,
  });

  /// Updates an existing budget.
  Future<Either<Failure, BudgetEntity>> updateBudget(BudgetEntity budget);

  /// Deletes a budget by its ID.
  Future<Either<Failure, void>> deleteBudget(int budgetId);

  /// Calculates the total budget summary (budgeted, spent, remaining).
  Future<Either<Failure, Map<String, double>>> calculateBudgetSummary({
    required int userId,
    required int year,
    required int month,
  });
}
