import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';

abstract class ITransactionRepository {
  Future<Either<Failure, void>> createTransaction(Transaction transaction);
  Future<Either<Failure, List<Transaction>>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? accountId,
    String? categoryId,
  });
  Future<Either<Failure, void>> deleteTransaction(String id);
}
