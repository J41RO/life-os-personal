import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';

/// Caso de uso para buscar transacciones
class SearchTransactionsUseCase {
  final TransactionRepository repository;

  SearchTransactionsUseCase(this.repository);

  Future<Either<Failure, List<TransactionEntity>>> call(
    int userId,
    String query,
  ) async {
    return await repository.searchTransactions(userId, query);
  }
}
