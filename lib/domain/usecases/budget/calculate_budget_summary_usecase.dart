import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/budget_repository.dart';

/// Use case to calculate the budget summary (total budgeted vs spent).
class CalculateBudgetSummaryUseCase {
  /// Repository for budget data.
  final BudgetRepository repository;

  /// Creates a [CalculateBudgetSummaryUseCase].
  CalculateBudgetSummaryUseCase(this.repository);

  /// Executes the use case.
  Future<Either<Failure, Map<String, double>>> call({
    required int userId,
    required int year,
    required int month,
  }) async {
    return await repository.calculateBudgetSummary(
      userId: userId,
      year: year,
      month: month,
    );
  }
}
