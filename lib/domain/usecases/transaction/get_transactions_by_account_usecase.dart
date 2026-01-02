import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for querying transactions by account
class GetTransactionsByAccountUseCase {
  /// Repository for transaction operations
  final TransactionRepository repository;

  /// Constructor
  GetTransactionsByAccountUseCase(this.repository);

  /// Execute the use case
  Future<Either<Failure, List<TransactionEntity>>> call({
    required int accountId,
  }) async {
    return await repository.getTransactionsByAccount(accountId);
  }
}
