import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/account_model.dart';

/// Implementación del repositorio de cuentas usando SQLite
class AccountRepositoryImpl implements AccountRepository {
  /// Instancia de DatabaseHelper para acceso a datos
  final DatabaseHelper databaseHelper;

  /// Constructor principal
  AccountRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, AccountEntity>> getAccount(int id) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (results.isEmpty) {
        return const Left(DatabaseFailure('Account not found'));
      }

      final model = AccountModel.fromMap(results.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get account: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, AccountEntity>> createAccount(
      AccountEntity account) async {
    try {
      final db = await databaseHelper.database;
      final model = AccountModel.fromEntity(account);
      final map = model.toMap();

      final id = await db.insert('accounts', map);

      final createdAccount = account.copyWith(id: id);
      return Right(createdAccount);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to create account: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, AccountEntity>> updateAccount(
      AccountEntity account) async {
    try {
      if (account.id == null) {
        return const Left(
            ValidationFailure('Account ID is required for update'));
      }

      final db = await databaseHelper.database;
      final model = AccountModel.fromEntity(account);
      final map = model.toMap();

      final rowsAffected = await db.update(
        'accounts',
        map,
        where: 'id = ?',
        whereArgs: [account.id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Account not found'));
      }

      return Right(account);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to update account: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount(int id) async {
    try {
      final db = await databaseHelper.database;
      final rowsAffected = await db.delete(
        'accounts',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Account not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to delete account: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<AccountEntity>>> getAccountsByUser(
      int userId) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'accounts',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );

      final accounts =
          results.map((map) => AccountModel.fromMap(map).toEntity()).toList();

      return Right(accounts);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get accounts: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<AccountEntity>>> getActiveAccounts(
      int userId) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'accounts',
        where: 'user_id = ? AND is_active = ?',
        whereArgs: [userId, 1],
        orderBy: 'created_at DESC',
      );

      final accounts =
          results.map((map) => AccountModel.fromMap(map).toEntity()).toList();

      return Right(accounts);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to get active accounts: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, AccountEntity>> updateBalance(
    int accountId,
    double newBalance,
  ) async {
    try {
      final db = await databaseHelper.database;

      // Primero obtener la cuenta para verificar existencia
      final results = await db.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [accountId],
      );

      if (results.isEmpty) {
        return const Left(DatabaseFailure('Account not found'));
      }

      // Actualizar balance
      final rowsAffected = await db.update(
        'accounts',
        {
          'balance': newBalance,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [accountId],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Failed to update balance'));
      }

      // Obtener cuenta actualizada
      final updatedResults = await db.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [accountId],
      );

      final model = AccountModel.fromMap(updatedResults.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to update balance: ${e.toString()}'));
    }
  }
}
