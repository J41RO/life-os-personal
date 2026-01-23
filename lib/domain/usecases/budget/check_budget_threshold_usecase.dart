import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/budget_repository.dart';

enum BudgetThresholdStatus {
  none,
  warning, // 80% - 99%
  exceeded, // >= 100%
}

class BudgetThresholdResult {
  final BudgetThresholdStatus status;
  final String categoryName;

  const BudgetThresholdResult(this.status, this.categoryName);
}

class CheckBudgetThresholdUseCase {
  final BudgetRepository repository;

  CheckBudgetThresholdUseCase(this.repository);

  Future<Either<Failure, BudgetThresholdResult>> call({
    required int userId,
    required int categoryId,
    required DateTime transactionDate,
  }) async {
    // We fetch all monthly budgets which includes the 'spent' calculation
    // including the recently added transaction.
    final result = await repository.getMonthlyBudgets(
      userId: userId,
      year: transactionDate.year,
      month: transactionDate.month,
    );

    return result.fold(
      (failure) => Left(failure),
      (budgets) {
        try {
          final budget = budgets.firstWhere(
            (b) => b.category?.id == categoryId,
          );

          final categoryName = budget.category?.name ?? 'Categoría';
          final percentage = budget.usagePercentage;

          if (percentage >= 1.0) {
            return Right(BudgetThresholdResult(
                BudgetThresholdStatus.exceeded, categoryName));
          } else if (percentage >= 0.8) {
            return Right(BudgetThresholdResult(
                BudgetThresholdStatus.warning, categoryName));
          } else {
            return Right(BudgetThresholdResult(
                BudgetThresholdStatus.none, categoryName));
          }
        } catch (_) {
          // No budget found for this category, so no threshold to check
          return const Right(
              BudgetThresholdResult(BudgetThresholdStatus.none, ''));
        }
      },
    );
  }
}
