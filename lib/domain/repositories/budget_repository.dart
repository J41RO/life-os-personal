import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/budget_entity.dart';

/// Repository interface for Budget operations
abstract class BudgetRepository {
  /// Get a budget by ID
  Future<Either<Failure, BudgetEntity>> getBudget(int id);

  /// Create a new budget
  Future<Either<Failure, BudgetEntity>> createBudget(BudgetEntity budget);

  /// Update an existing budget
  Future<Either<Failure, BudgetEntity>> updateBudget(BudgetEntity budget);

  /// Delete a budget by ID
  Future<Either<Failure, void>> deleteBudget(int id);

  /// Get all budgets for a user
  Future<Either<Failure, List<BudgetEntity>>> getBudgetsByUser(int userId);
}
