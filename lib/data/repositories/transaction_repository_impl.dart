import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import 'package:dio/dio.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/entities/sort_option.dart';
import '../datasources/local/database_helper.dart';
import '../models/transaction_model.dart';

/// Implementación del repositorio de transacciones
class TransactionRepositoryImpl implements TransactionRepository {
  /// Helper de base de datos
  final DatabaseHelper databaseHelper;
  final Dio _dio;

  /// Constructor
  TransactionRepositoryImpl({
    required this.databaseHelper,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  String get _baseQuery => '''
    SELECT 
      t.*,
      c.id as cat_id, c.name as cat_name, c.type as cat_type, c.icon as cat_icon, c.color as cat_color, c.parent_id as cat_parent_id,
      p.id as payee_id, p.name as payee_name, p.type as payee_type, p.icon as payee_icon
    FROM transactions t
    LEFT JOIN categories c ON t.category_id = c.id
    LEFT JOIN payees p ON t.payee_id = p.id
  ''';

  @override
  Future<Either<Failure, TransactionEntity>> getTransaction(int id) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.rawQuery(
        '$_baseQuery WHERE t.id = ?',
        [id],
      );

      if (results.isEmpty) {
        return const Left(DatabaseFailure('Transaction not found'));
      }

      final model = TransactionModel.fromMap(results.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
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

      // We don't save nested objects via Transaction write, only FKs.
      // Make sure Map only contains table columns.
      // TransactionModel.toMap() already handles this by filtering nulls.

      final id = await db.insert('transactions', map);

      // Return with potentially loaded relations?
      // For simplicity, we assume generic create returns just the entity data we passed + ID.
      final createdTransaction = transaction.copyWith(id: id);
      return Right(createdTransaction);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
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
      return Left(DatabaseFailure(e.toString()));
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
      return Left(DatabaseFailure(e.toString()));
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
      final results = await db.rawQuery(
        '$_baseQuery WHERE t.user_id = ? ORDER BY t.transaction_date DESC',
        [userId],
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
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
      final results = await db.rawQuery(
        '$_baseQuery WHERE t.account_id = ? ORDER BY t.transaction_date DESC',
        [accountId],
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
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
      final results = await db.rawQuery(
        '$_baseQuery WHERE t.category_id = ? ORDER BY t.transaction_date DESC',
        [categoryId],
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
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
      final results = await db.rawQuery(
        '$_baseQuery WHERE t.user_id = ? AND t.type = ? ORDER BY t.transaction_date DESC',
        [userId, type],
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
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
    DateTime endDate, {
    SortOption sortOption = SortOption.dateDesc,
  }) async {
    try {
      final db = await databaseHelper.database;

      // Convertir fechas a formato YYYY-MM-DD para comparación en SQLite
      final startDateStr = startDate.toIso8601String().split('T')[0];
      final endDateStr = endDate.toIso8601String().split('T')[0];

      String orderBy;
      switch (sortOption) {
        case SortOption.dateDesc:
          orderBy = 't.transaction_date DESC';
          break;
        case SortOption.dateAsc:
          orderBy = 't.transaction_date ASC';
          break;
        case SortOption.amountDesc:
          orderBy = 't.amount DESC';
          break;
        case SortOption.amountAsc:
          orderBy = 't.amount ASC';
          break;
      }

      final results = await db.rawQuery(
        '$_baseQuery WHERE t.user_id = ? AND t.transaction_date >= ? AND t.transaction_date <= ? ORDER BY $orderBy',
        [userId, startDateStr, endDateStr],
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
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
      final results = await db.rawQuery(
        '$_baseQuery WHERE t.user_id = ? AND t.is_recurring = ? ORDER BY t.transaction_date DESC',
        [userId, 1],
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure(
          'Failed to get recurring transactions: ${e.toString()}',
        ),
      );
    }
  }

  // --- Exchange Rate Logic ---

  @override
  Future<Either<Failure, double>> getExchangeRate({
    required String from,
    required String to,
  }) async {
    if (from == to) return const Right(1.0);

    final db = await databaseHelper.database;
    final date = DateTime.now().toIso8601String().split('T')[0];

    // ** PRIORITY 1: Check Manual Override in DB **
    try {
      // Try direct Manual
      final manualResults = await db.query(
        'exchange_rates',
        where:
            'from_currency = ? AND to_currency = ? AND date = ? AND is_manual = 1',
        whereArgs: [from, to, date],
      );

      if (manualResults.isNotEmpty) {
        final rate = manualResults.first['rate'] as double;
        return Right(rate);
      }

      // Try inverse Manual
      final manualResultsInverse = await db.query(
        'exchange_rates',
        where:
            'from_currency = ? AND to_currency = ? AND date = ? AND is_manual = 1',
        whereArgs: [to, from, date],
      );

      if (manualResultsInverse.isNotEmpty) {
        final rateInverse = manualResultsInverse.first['rate'] as double;
        return Right(1.0 / rateInverse);
      }
    } catch (e) {
      // Ignore DB read errors here, proceed to API
    }

    // ** PRIORITY 2: Try API **
    try {
      // Try direct: FROM -> TO
      return await _fetchRateFromApi(from, to, false);
    } on DioException catch (e) {
      // If 404 (Not Found), it likely means 'from' currency is not supported as base.
      // Try inverse: TO -> FROM and invert the rate.
      if (e.response?.statusCode == 404) {
        try {
          return await _fetchRateFromApi(to, from, true);
        } catch (_) {
          // If inverse also fails, fall through to DB fallback
        }
      }
      // ** PRIORITY 3: Fallback (Any cached rate) **
      try {
        // Try direct from DB (Any source)
        final results = await db.query(
          'exchange_rates',
          where: 'from_currency = ? AND to_currency = ? AND date = ?',
          whereArgs: [from, to, date],
        );

        if (results.isNotEmpty) {
          final rate = results.first['rate'] as double;
          return Right(rate);
        }

        // Try inverse from DB (Any source)
        final resultsInverse = await db.query(
          'exchange_rates',
          where: 'from_currency = ? AND to_currency = ? AND date = ?',
          whereArgs: [to, from, date],
        );

        if (resultsInverse.isNotEmpty) {
          final rateInverse = resultsInverse.first['rate'] as double;
          return Right(1.0 / rateInverse);
        }
      } catch (e) {
        // Fallback failed
      }

      // If all failed
      return Left(ServerFailure('Exchange rate not available for $from - $to'));
    }
  }

  @override
  Future<Either<Failure, void>> saveExchangeRate({
    required String fromCurrency,
    required String toCurrency,
    required double rate,
    required DateTime date,
  }) async {
    try {
      final db = await databaseHelper.database;
      final dateStr = date.toIso8601String().split('T')[0];

      await db.insert(
        'exchange_rates',
        {
          'from_currency': fromCurrency,
          'to_currency': toCurrency,
          'rate': rate,
          'date': dateStr,
          'is_manual': 1, // Explicitly Manual
          'created_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Update cache immediately to reflect manual change if online
      final cacheKey = '${fromCurrency}_$toCurrency';
      _rateCache[cacheKey] = rate;
      _rateCache['${toCurrency}_$fromCurrency'] = 1.0 / rate;

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>>
      getExchangeRatesHistory() async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'exchange_rates',
        orderBy: 'date DESC',
      );
      return Right(results);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> searchTransactions(
    int userId,
    String query,
  ) async {
    try {
      final db = await databaseHelper.database;
      final likeQuery = '%$query%';

      final results = await db.rawQuery(
        '$_baseQuery WHERE t.user_id = ? AND (t.description LIKE ? OR t.notes LIKE ? OR c.name LIKE ? OR p.name LIKE ?) ORDER BY t.transaction_date DESC',
        [userId, likeQuery, likeQuery, likeQuery, likeQuery],
      );

      final transactions = results
          .map((map) => TransactionModel.fromMap(map).toEntity())
          .toList();

      return Right(transactions);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure(
          'Failed to search transactions: ${e.toString()}',
        ),
      );
    }
  }

  // --- Helpers ---

  final Map<String, double> _rateCache = {};

  Future<Either<Failure, double>> _fetchRateFromApi(
      String from, String to, bool isInverse) async {
    final cacheKey = '${from}_$to';
    if (_rateCache.containsKey(cacheKey)) {
      return Right(_rateCache[cacheKey]!);
    }

    final response = await _dio.get(
      'https://api.frankfurter.app/latest',
      queryParameters: {
        'from': from,
        'to': to,
      },
    );

    if (response.statusCode == 200) {
      final data = response.data;
      if (data['rates'] != null && data['rates'][to] != null) {
        final rate = (data['rates'][to] as num).toDouble();

        // Cache in memory
        final finalRate = isInverse ? (1.0 / rate) : rate;
        _rateCache[cacheKey] = finalRate;
        _rateCache['${to}_$from'] = 1.0 / finalRate;

        // Save to DB for today (historical persistence)
        // Only if NO manual override exists?
        _saveRateToDb(from, to, finalRate);

        return Right(finalRate);
      }
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );
  }

  Future<void> _saveRateToDb(String from, String to, double rate) async {
    try {
      final db = await databaseHelper.database;
      final date = DateTime.now().toIso8601String().split('T')[0];

      // Check if manual entry exists before overwriting
      final manualCheck = await db.query(
        'exchange_rates',
        where:
            'from_currency = ? AND to_currency = ? AND date = ? AND is_manual = 1',
        whereArgs: [from, to, date],
      );

      if (manualCheck.isNotEmpty) {
        // Do not overwrite manual entry with API data
        return;
      }

      await db.insert(
        'exchange_rates',
        {
          'from_currency': from,
          'to_currency': to,
          'rate': rate,
          'date': date,
          'is_manual': 0, // API source
          'created_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      // Ignore DB errors during cache save
    }
  }

  @override
  Future<Either<Failure, double?>> getExchangeRateForDate({
    required String from,
    required String to,
    required DateTime date,
  }) async {
    try {
      if (from == to) return const Right(1.0);

      final db = await databaseHelper.database;
      final dateStr = date.toIso8601String().split('T')[0];

      // Try direct
      final results = await db.query(
        'exchange_rates',
        where: 'from_currency = ? AND to_currency = ? AND date = ?',
        whereArgs: [from, to, dateStr],
        orderBy: 'is_manual DESC', // Prefer manual if multiple
        limit: 1,
      );

      if (results.isNotEmpty) {
        return Right(results.first['rate'] as double);
      }

      // Try inverse
      final resultsInverse = await db.query(
        'exchange_rates',
        where: 'from_currency = ? AND to_currency = ? AND date = ?',
        whereArgs: [to, from, dateStr],
        orderBy: 'is_manual DESC',
        limit: 1,
      );

      if (resultsInverse.isNotEmpty) {
        final rate = resultsInverse.first['rate'] as double;
        return Right(1.0 / rate);
      }

      return const Right(null); // Not found
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
