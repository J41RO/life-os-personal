import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/recurring_transaction_entity.dart';
import '../entities/transaction_entity.dart';

abstract class RecurringTransactionRepository {
  Future<Either<Failure, List<RecurringTransactionEntity>>>
      getAllRecurringTransactions(int userId);

  Future<Either<Failure, RecurringTransactionEntity>> getRecurringTransaction(
      int id);

  Future<Either<Failure, RecurringTransactionEntity>>
      createRecurringTransaction(RecurringTransactionEntity transaction);

  Future<Either<Failure, RecurringTransactionEntity>>
      updateRecurringTransaction(RecurringTransactionEntity transaction);

  Future<Either<Failure, void>> deleteRecurringTransaction(int id);

  /// Checks for recurring transactions that trigger today or before
  Future<Either<Failure, List<RecurringTransactionEntity>>>
      getDueRecurringTransactions(int userId);

  /// Processes a recurring transaction: creates the real transaction and advances the next_run_date
  Future<Either<Failure, TransactionEntity>> processRecurringTransaction(
      RecurringTransactionEntity recurringTransaction);

  /// Skips the current occurrence of a recurring transaction (advances date without creating transaction)
  Future<Either<Failure, RecurringTransactionEntity>> skipRecurringTransaction(
      RecurringTransactionEntity recurringTransaction);
}
