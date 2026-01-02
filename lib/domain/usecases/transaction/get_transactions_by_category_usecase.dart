import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for querying transactions by category
class GetTransactionsByCategoryUseCase {
  /// Repository for transaction operations
  final TransactionRepository repository;

  /// Constructor
  GetTransactionsByCategoryUseCase(this.repository);

  /// Execute the use case
  Future<Either<Failure, List<TransactionEntity>>> call({
    required int categoryId,
  }) async {
    return await repository.getTransactionsByCategory(categoryId);
  }
}
