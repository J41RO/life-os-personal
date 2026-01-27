import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/recurring_transaction_repository.dart';
import '../../entities/recurring_transaction_entity.dart';

class GetRecurringTransactionsUseCase {
  final RecurringTransactionRepository repository;

  GetRecurringTransactionsUseCase(this.repository);

  Future<Either<Failure, List<RecurringTransactionEntity>>> call(
      int userId) async {
    return await repository.getAllRecurringTransactions(userId);
  }
}
