import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../repositories/transaction_repository.dart';

/// Use case to delete a transaction
class DeleteTransactionUseCase {
  /// The transaction repository
  final TransactionRepository repository;

  /// Constructor
  DeleteTransactionUseCase(this.repository);

  /// Execute the use case
  Future<Either<Failure, void>> call(int transactionId) async {
    return await repository.deleteTransaction(transactionId);
  }
}
