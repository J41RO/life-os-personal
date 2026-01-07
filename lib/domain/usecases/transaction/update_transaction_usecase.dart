import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';

/// Use case to update a transaction
class UpdateTransactionUseCase {
  /// The transaction repository
  final TransactionRepository repository;

  /// Constructor
  UpdateTransactionUseCase(this.repository);

  /// Execute the use case
  Future<Either<Failure, TransactionEntity>> call(
      TransactionEntity transaction) async {
    // Check amount
    if (transaction.amount <= 0) {
      return const Left(ValidationFailure('Amount must be greater than zero'));
    }
    // Description is optional in UI (and mapped to notes mostly), so we allow empty description.
    // If needed we can default it.
    return await repository.updateTransaction(transaction);
  }
}
