import 'package:dartz/dartz.dart';
import '../../entities/budget_entity.dart';
import '../../repositories/budget_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for deactivating a budget
class DeactivateBudgetUseCase {
  /// Budget Repository
  final BudgetRepository repository;

  /// Constructor
  DeactivateBudgetUseCase(this.repository);

  /// Execute use case
  Future<Either<Failure, BudgetEntity>> call({
    required int budgetId,
  }) async {
    final budgetResult = await repository.getBudget(budgetId);

    return await budgetResult.fold(
      (failure) => Left(failure),
      (budget) async {
        if (!budget.isActive) {
          return const Left(ValidationFailure('Budget is already inactive'));
        }

        final updatedBudget = budget.copyWith(
          isActive: false,
          updatedAt: DateTime.now(),
        );

        return await repository.updateBudget(updatedBudget);
      },
    );
  }
}
