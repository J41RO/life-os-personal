import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/repositories/debt_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/debt_model.dart';

class DebtRepositoryImpl implements DebtRepository {
  final DatabaseHelper databaseHelper;

  DebtRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, List<DebtEntity>>> getDebts(int userId) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'debts',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'due_date ASC', // Sort by due date (soonest first)
      );

      // Separate active vs paid could be handled in UI or here.
      // For now returning all, let UI filter or sort.
      final debts =
          results.map((map) => DebtModel.fromMap(map).toEntity()).toList();
      return Right(debts);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get debts: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, DebtEntity>> getDebt(int id) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'debts',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (results.isEmpty) {
        return const Left(DatabaseFailure('Debt not found'));
      }

      return Right(DebtModel.fromMap(results.first).toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get debt: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, DebtEntity>> createDebt(DebtEntity debt) async {
    try {
      final db = await databaseHelper.database;
      final model = DebtModel.fromEntity(debt);
      final id = await db.insert('debts', model.toMap());

      return Right(debt.copyWith(id: id));
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to create debt: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, DebtEntity>> updateDebt(DebtEntity debt) async {
    try {
      if (debt.id == null) {
        return const Left(ValidationFailure('Debt ID is required for update'));
      }

      final db = await databaseHelper.database;
      final model = DebtModel.fromEntity(debt);
      final rows = await db.update(
        'debts',
        model.toMap(),
        where: 'id = ?',
        whereArgs: [debt.id],
      );

      if (rows == 0) {
        return const Left(DatabaseFailure('Debt not found'));
      }

      return Right(debt);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to update debt: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDebt(int id) async {
    try {
      final db = await databaseHelper.database;
      final rows = await db.delete(
        'debts',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (rows == 0) {
        return const Left(DatabaseFailure('Debt not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to delete debt: ${e.toString()}'));
    }
  }
}
