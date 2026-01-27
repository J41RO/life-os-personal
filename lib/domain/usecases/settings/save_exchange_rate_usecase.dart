import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/transaction_repository.dart';

class SaveExchangeRateUseCase {
  final TransactionRepository repository;

  SaveExchangeRateUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String fromCurrency,
    required String toCurrency,
    required double rate,
    required DateTime date,
  }) {
    return repository.saveExchangeRate(
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      rate: rate,
      date: date,
    );
  }
}
