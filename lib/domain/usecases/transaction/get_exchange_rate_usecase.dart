import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/transaction_repository.dart';

class GetExchangeRateUseCase {
  final TransactionRepository repository;

  GetExchangeRateUseCase(this.repository);

  Future<Either<Failure, double>> call(
      {required String from, required String to}) async {
    return await repository.getExchangeRate(from: from, to: to);
  }
}
