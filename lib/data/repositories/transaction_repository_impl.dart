import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../datasources/local/i_user_local_data_source.dart';

class TransactionRepositoryImpl implements ITransactionRepository {
  final IUserLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, void>> createTransaction(
    Transaction transaction,
  ) async {
    try {
      await localDataSource.saveTransaction(transaction);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? accountId,
    String? categoryId,
  }) async {
    try {
      final user = await localDataSource.getUser();
      final transactions = await localDataSource.getTransactions(
        userId: user.id,
        startDate: startDate,
        endDate: endDate,
        accountId: accountId,
        categoryId: categoryId,
      );
      return Right(transactions);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      await localDataSource.deleteTransaction(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }
}
