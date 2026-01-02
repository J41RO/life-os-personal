import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for calculating monthly expenses
class CalculateMonthlyExpensesUseCase {
  /// Repository for transaction operations
  final TransactionRepository repository;

  /// Constructor
  CalculateMonthlyExpensesUseCase(this.repository);

  /// Execute the use case
  Future<Either<Failure, double>> call({
    required int userId,
    required int year,
    required int month,
  }) async {
    if (month < 1 || month > 12) {
      return const Left(ValidationFailure('Month must be between 1 and 12'));
    }

    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    final transactionsResult = await repository.getTransactionsByDateRange(
      userId,
      startDate,
      endDate,
    );

    return transactionsResult.map((transactions) {
      final expenses = transactions.where((t) => t.type == 'expense');
      return expenses.fold<double>(0.0, (sum, t) => sum + t.amount);
    });
  }
}
