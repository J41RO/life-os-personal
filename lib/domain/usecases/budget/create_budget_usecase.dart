import 'package:dartz/dartz.dart';
import '../../entities/budget_entity.dart';
import '../../repositories/budget_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for creating a budget
class CreateBudgetUseCase {
  /// Budget Repository
  final BudgetRepository repository;

  /// Constructor
  CreateBudgetUseCase(this.repository);

  /// Execute use case
  Future<Either<Failure, BudgetEntity>> call({
    required int userId,
    required int categoryId,
    required double amount,
    required String period,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    // Validaciones
    if (amount <= 0) {
      return const Left(
          ValidationFailure('Budget amount must be greater than 0'));
    }

    const validPeriods = ['monthly', 'weekly', 'yearly', 'custom'];
    if (!validPeriods.contains(period)) {
      return const Left(ValidationFailure('Invalid period type'));
    }

    if (endDate.isBefore(startDate)) {
      return const Left(ValidationFailure('End date must be after start date'));
    }

    final now = DateTime.now();
    final budget = BudgetEntity(
      userId: userId,
      categoryId: categoryId,
      amount: amount,
      period: period,
      startDate: startDate,
      endDate: endDate,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    return await repository.createBudget(budget);
  }
}
