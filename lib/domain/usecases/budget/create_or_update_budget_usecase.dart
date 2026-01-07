import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/budget_entity.dart';
import '../../repositories/budget_repository.dart';

/// Use case to create a new budget or update an existing one if it matches the criteria.
class CreateOrUpdateBudgetUseCase {
  /// Repository for budget data.
  final BudgetRepository repository;

  /// Creates a [CreateOrUpdateBudgetUseCase].
  CreateOrUpdateBudgetUseCase(this.repository);

  /// Executes the use case.
  Future<Either<Failure, BudgetEntity>> call({
    required int userId,
    required int categoryId,
    required double amount,
    required int month,
    required int year,
  }) async {
    // Check if budget already exists for this category/month/year
    final existingBudgetResult = await repository.getBudgetByCategory(
      userId: userId,
      categoryId: categoryId,
      year: year,
      month: month,
    );

    return existingBudgetResult.fold(
      (failure) => Left(failure),
      (existingBudget) async {
        if (existingBudget != null) {
          // Update existing budget
          final updatedBudget = existingBudget.copyWith(
            amount: amount,
            updatedAt: DateTime.now(),
          );
          return await repository.updateBudget(updatedBudget);
        } else {
          // Create new budget
          final newBudget = BudgetEntity(
            userId: userId,
            categoryId: categoryId,
            amount: amount,
            month: month,
            year: year,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          return await repository.createBudget(newBudget);
        }
      },
    );
  }
}
