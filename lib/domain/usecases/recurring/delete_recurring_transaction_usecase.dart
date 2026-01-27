import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/recurring_transaction_repository.dart';

class DeleteRecurringTransactionUseCase {
  final RecurringTransactionRepository repository;

  DeleteRecurringTransactionUseCase(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteRecurringTransaction(id);
  }
}
