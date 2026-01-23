import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../entities/sort_option.dart';
import '../../../core/errors/failures.dart';

/// UseCase for querying monthly transactions
class GetMonthlyTransactionsUseCase {
  /// Repository for transaction operations
  final TransactionRepository repository;

  /// Constructor
  GetMonthlyTransactionsUseCase(this.repository);

  /// Execute the use case
  Future<Either<Failure, List<TransactionEntity>>> call({
    required int userId,
    required int year,
    required int month,
    SortOption sortOption = SortOption.dateDesc,
  }) async {
    if (month < 1 || month > 12) {
      return const Left(ValidationFailure('Month must be between 1 and 12'));
    }

    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    return await repository.getTransactionsByDateRange(
      userId,
      startDate,
      endDate,
      sortOption: sortOption,
    );
  }
}
