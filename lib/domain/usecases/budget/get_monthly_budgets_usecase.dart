import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/budget_entity.dart';
import '../../repositories/budget_repository.dart';

/// Use case to retrieve all budgets for a specific month and year.
class GetMonthlyBudgetsUseCase {
  /// Repository for budget data.
  final BudgetRepository repository;

  /// Creates a [GetMonthlyBudgetsUseCase].
  GetMonthlyBudgetsUseCase(this.repository);

  /// Executes the use case.
  Future<Either<Failure, List<BudgetEntity>>> call({
    required int userId,
    required int year,
    required int month,
  }) async {
    return await repository.getMonthlyBudgets(
      userId: userId,
      year: year,
      month: month,
    );
  }
}
