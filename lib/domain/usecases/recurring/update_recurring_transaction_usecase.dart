import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/recurring_transaction_repository.dart';
import '../../entities/recurring_transaction_entity.dart';

class UpdateRecurringTransactionUseCase {
  final RecurringTransactionRepository repository;

  UpdateRecurringTransactionUseCase(this.repository);

  Future<Either<Failure, RecurringTransactionEntity>> call(
      RecurringTransactionEntity transaction) async {
    return await repository.updateRecurringTransaction(transaction);
  }
}
