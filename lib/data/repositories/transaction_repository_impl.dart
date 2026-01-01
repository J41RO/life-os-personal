import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/transaction_model.dart';

/// Implementación del repositorio de transacciones usando SQLite
class TransactionRepositoryImpl implements TransactionRepository {
  /// Helper para acceso a la base de datos
  final DatabaseHelper databaseHelper;

  /// Constructor qye inyecta la dependencia de [DatabaseHelper]
  TransactionRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, TransactionEntity>> getTransaction(int id) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (results.isEmpty) {
        return const Left(DatabaseFailure('Transaction not found'));
      }

      final model = TransactionModel.fromMap(results.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to get transaction: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> createTransaction(
    TransactionEntity transaction,
  ) async {
    try {
      final db = await databaseHelper.database;
      final model = TransactionModel.fromEntity(transaction);
      final map = model.toMap();

      final id = await db.insert('transactions', map);

      final createdTransaction = transaction.copyWith(id: id);
      return Right(createdTransaction);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to create transaction: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> updateTransaction(
    TransactionEntity transaction,
  ) async {
    try {
      if (transaction.id == null) {
        return const Left(
          ValidationFailure('Transaction ID is required for update'),
        );
      }

      final db = await databaseHelper.database;
      final model = TransactionModel.fromEntity(transaction);
      final map = model.toMap();

      final rowsAffected = await db.update(
        'transactions',
        map,
        where: 'id = ?',
        whereArgs: [transaction.id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Transaction not found'));
      }

      return Right(transaction);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to update transaction: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(int id) async {
    try {
      final db = await databaseHelper.database;
      final rowsAffected = await db.delete(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Transaction not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to delete transaction: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByUser(
    int userId,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'transactions',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'transaction_date DESC',
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to get transactions: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByAccount(
    int accountId,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'transactions',
        where: 'account_id = ?',
        whereArgs: [accountId],
        orderBy: 'transaction_date DESC',
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure(
          'Failed to get transactions by account: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByCategory(
    int categoryId,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'transactions',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        orderBy: 'transaction_date DESC',
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure(
          'Failed to get transactions by category: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByType(
    int userId,
    String type,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'transactions',
        where: 'user_id = ? AND type = ?',
        whereArgs: [userId, type],
        orderBy: 'transaction_date DESC',
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure(
          'Failed to get transactions by type: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final db = await databaseHelper.database;

      // Convertir fechas a formato YYYY-MM-DD para comparación en SQLite
      final startDateStr = startDate.toIso8601String().split('T')[0];
      final endDateStr = endDate.toIso8601String().split('T')[0];

      final results = await db.query(
        'transactions',
        where:
            'user_id = ? AND transaction_date >= ? AND transaction_date <= ?',
        whereArgs: [userId, startDateStr, endDateStr],
        orderBy: 'transaction_date DESC',
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure(
          'Failed to get transactions by date range: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getRecurringTransactions(
    int userId,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'transactions',
        where: 'user_id = ? AND is_recurring = ?',
        whereArgs: [userId, 1],
        orderBy: 'transaction_date DESC',
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
        UnexpectedFailure(
          'Failed to get recurring transactions: ${e.toString()}',
        ),
      );
    }
  }
}
