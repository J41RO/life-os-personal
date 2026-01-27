import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/recurring_transaction_repository.dart';
import '../../entities/recurring_transaction_entity.dart';
import '../../entities/transaction_entity.dart';

class ProcessRecurringTransactionUseCase {
  final RecurringTransactionRepository repository;

  ProcessRecurringTransactionUseCase(this.repository);

  Future<Either<Failure, TransactionEntity>> call(
      RecurringTransactionEntity transaction) async {
    return await repository.processRecurringTransaction(transaction);
  }
}
