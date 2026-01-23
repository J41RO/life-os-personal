import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/transaction_repository.dart';

class GetExchangeRatesUseCase {
  final TransactionRepository repository;

  GetExchangeRatesUseCase(this.repository);

  Future<Either<Failure, List<Map<String, dynamic>>>> call() {
    return repository.getExchangeRatesHistory();
  }
}
