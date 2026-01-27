import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/recurring_transaction_repository.dart';
import '../../entities/recurring_transaction_entity.dart';

class CheckDueRecurringTransactionsUseCase {
  final RecurringTransactionRepository repository;

  CheckDueRecurringTransactionsUseCase(this.repository);

  Future<Either<Failure, List<RecurringTransactionEntity>>> call(
      int userId) async {
    return await repository.getDueRecurringTransactions(userId);
  }
}
