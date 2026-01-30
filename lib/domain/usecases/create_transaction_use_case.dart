import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_transaction_repository.dart';

class CreateTransactionUseCase implements UseCase<void, Transaction> {
  final ITransactionRepository repository;

  CreateTransactionUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Transaction params) async {
    return await repository.createTransaction(params);
  }
}
