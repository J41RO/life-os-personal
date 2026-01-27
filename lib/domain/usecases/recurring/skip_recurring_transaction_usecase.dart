import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/recurring_transaction_repository.dart';
import '../../entities/recurring_transaction_entity.dart';

class SkipRecurringTransactionUseCase {
  final RecurringTransactionRepository repository;

  SkipRecurringTransactionUseCase(this.repository);

  Future<Either<Failure, RecurringTransactionEntity>> call(
      RecurringTransactionEntity transaction) async {
    return await repository.skipRecurringTransaction(transaction);
  }
}
