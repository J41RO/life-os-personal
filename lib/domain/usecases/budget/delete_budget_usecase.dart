import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/budget_repository.dart';

/// Use case to delete a budget by ID.
class DeleteBudgetUseCase {
  /// Repository for budget data.
  final BudgetRepository repository;

  /// Creates a [DeleteBudgetUseCase].
  DeleteBudgetUseCase(this.repository);

  /// Executes the use case.
  Future<Either<Failure, void>> call(int budgetId) async {
    return await repository.deleteBudget(budgetId);
  }
}
