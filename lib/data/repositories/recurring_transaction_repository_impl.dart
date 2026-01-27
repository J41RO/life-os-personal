import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/recurring_transaction_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/recurring_transaction_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/recurring_transaction_model.dart';
import '../models/transaction_model.dart';

class RecurringTransactionRepositoryImpl
    implements RecurringTransactionRepository {
  final DatabaseHelper databaseHelper;

  RecurringTransactionRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, List<RecurringTransactionEntity>>>
      getAllRecurringTransactions(int userId) async {
    try {
      final db = await databaseHelper.database;

      // We join with categories and payees for rich display
      final result = await db.rawQuery('''
        SELECT 
          rt.*, 
          c.name as category_name, c.type as category_type, c.color as category_color, c.icon as category_icon,
          p.name as payee_name, p.type as payee_type, p.icon as payee_icon
        FROM recurring_transactions rt
        LEFT JOIN categories c ON rt.category_id = c.id
        LEFT JOIN payees p ON rt.payee_id = p.id
        WHERE rt.user_id = ?
        ORDER BY rt.next_run_date ASC
      ''', [userId]);

      final List<RecurringTransactionEntity> list = result
          .map((e) => RecurringTransactionModel.fromMap(e).toEntity())
          .toList();

      return Right(list);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get recurring transactions: $e'));
    }
  }

  @override
  Future<Either<Failure, RecurringTransactionEntity>> getRecurringTransaction(
      int id) async {
    try {
      final db = await databaseHelper.database;
      final result = await db
          .query('recurring_transactions', where: 'id = ?', whereArgs: [id]);

      if (result.isEmpty) {
        return const Left(DatabaseFailure('Recurring transaction not found'));
      }

      return Right(RecurringTransactionModel.fromMap(result.first).toEntity());
    } catch (e) {
      return Left(DatabaseFailure('Failed to get recurring transaction: $e'));
    }
  }

  @override
  Future<Either<Failure, RecurringTransactionEntity>>
      createRecurringTransaction(RecurringTransactionEntity transaction) async {
    try {
      final db = await databaseHelper.database;
      final model = RecurringTransactionModel.fromEntity(transaction);
      final id = await db.insert('recurring_transactions', model.toMap());
      return Right(transaction.copyWith(id: id));
    } catch (e) {
      return Left(
          DatabaseFailure('Failed to create recurring transaction: $e'));
    }
  }

  @override
  Future<Either<Failure, RecurringTransactionEntity>>
      updateRecurringTransaction(RecurringTransactionEntity transaction) async {
    try {
      final db = await databaseHelper.database;
      final model = RecurringTransactionModel.fromEntity(transaction);

      final count = await db.update('recurring_transactions', model.toMap(),
          where: 'id = ?', whereArgs: [transaction.id]);

      if (count == 0) {
        return const Left(
            DatabaseFailure('Recurring transaction not found for update'));
      }

      return Right(transaction);
    } catch (e) {
      return Left(
          DatabaseFailure('Failed to update recurring transaction: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecurringTransaction(int id) async {
    try {
      final db = await databaseHelper.database;
      await db
          .delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
      return const Right(null);
    } catch (e) {
      return Left(
          DatabaseFailure('Failed to delete recurring transaction: $e'));
    }
  }

  @override
  Future<Either<Failure, List<RecurringTransactionEntity>>>
      getDueRecurringTransactions(int userId) async {
    try {
      final db = await databaseHelper.database;
      final now = DateTime.now();
      // Find active transactions where next_run_date <= today end of day
      final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final result = await db.rawQuery('''
        SELECT 
          rt.*, 
          c.name as category_name, c.type as category_type, c.color as category_color, c.icon as category_icon,
          p.name as payee_name, p.type as payee_type, p.icon as payee_icon
        FROM recurring_transactions rt
        LEFT JOIN categories c ON rt.category_id = c.id
        LEFT JOIN payees p ON rt.payee_id = p.id
        WHERE rt.user_id = ? AND rt.is_active = 1 AND rt.next_run_date <= ?
      ''', [userId, todayEnd.toIso8601String()]);

      final List<RecurringTransactionEntity> list = result
          .map((e) => RecurringTransactionModel.fromMap(e).toEntity())
          .toList();

      return Right(list);
    } catch (e) {
      return Left(DatabaseFailure('Failed to check due transactions: $e'));
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> processRecurringTransaction(
      RecurringTransactionEntity recurring) async {
    try {
      final db = await databaseHelper.database;

      // 1. Create the real transaction
      final now = DateTime.now();
      final transaction = TransactionEntity(
        userId: recurring.userId,
        accountId: recurring.accountId,
        categoryId: recurring.categoryId,
        payeeId: recurring.payeeId,
        type: recurring.type,
        amount: recurring.amount,
        description: recurring.description ?? 'Pago recurrente',
        transactionDate: now, // Real payment date is NOW
        isRecurring: true, // Marked as generated by recurring
        isPending: false,
        createdAt: now,
        updatedAt: now,
        notes: 'Generado automáticamente',
        tags: 'recurrente',
      );

      final transactionModel = TransactionModel.fromEntity(transaction);

      // Start Transaction
      return await db.transaction((txn) async {
        // A. Insert Transaction
        final txId = await txn.insert('transactions', transactionModel.toMap());

        // B. Update Account Balance
        // Logic similar to TransactionRepository
        if (recurring.type == 'expense' || recurring.type == 'transfer') {
          await txn.rawUpdate(
              'UPDATE accounts SET balance = balance - ? WHERE id = ?',
              [recurring.amount, recurring.accountId]);
        }
        if (recurring.type == 'income') {
          await txn.rawUpdate(
              'UPDATE accounts SET balance = balance + ? WHERE id = ?',
              [recurring.amount, recurring.accountId]);
        }

        // C. Calculate Next Run Date
        final nextDate =
            _calculateNextDate(recurring.nextRunDate, recurring.frequency);

        // D. Update Recurring Record
        await txn.update(
            'recurring_transactions',
            {
              'next_run_date': nextDate.toIso8601String(),
              'last_run_date': now.toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [recurring.id]);

        return Right(transaction.copyWith(id: txId));
      });
    } catch (e) {
      return Left(
          DatabaseFailure('Failed to process recurring transaction: $e'));
    }
  }

  @override
  Future<Either<Failure, RecurringTransactionEntity>> skipRecurringTransaction(
      RecurringTransactionEntity recurring) async {
    try {
      final db = await databaseHelper.database;
      final nextDate =
          _calculateNextDate(recurring.nextRunDate, recurring.frequency);

      await db.update(
          'recurring_transactions',
          {
            'next_run_date': nextDate.toIso8601String(),
            // Don't update last_run_date because it didn't run
          },
          where: 'id = ?',
          whereArgs: [recurring.id]);

      return Right(recurring.copyWith(nextRunDate: nextDate));
    } catch (e) {
      return Left(DatabaseFailure('Failed to skip recurring transaction: $e'));
    }
  }

  DateTime _calculateNextDate(DateTime currentDate, Frequency frequency) {
    switch (frequency) {
      case Frequency.daily:
        return currentDate.add(const Duration(days: 1));
      case Frequency.weekly:
        return currentDate.add(const Duration(days: 7));
      case Frequency.biweekly:
        return currentDate.add(const Duration(days: 14));
      case Frequency.monthly:
        // Handle end of month edge cases broadly (Dart handles overlap by going to next month)
        // ideally we would want to "pin" the day, but simple add month is usually sufficient for MVP
        return DateTime(
            currentDate.year, currentDate.month + 1, currentDate.day);
      case Frequency.quarterly:
        return DateTime(
            currentDate.year, currentDate.month + 3, currentDate.day);
      case Frequency.yearly:
        return DateTime(
            currentDate.year + 1, currentDate.month, currentDate.day);
    }
  }
}
