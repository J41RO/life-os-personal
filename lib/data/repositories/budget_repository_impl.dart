import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/budget_model.dart';

/// Implementation of BudgetRepository using SQLite
class BudgetRepositoryImpl implements BudgetRepository {
  /// Database helper instance
  final DatabaseHelper databaseHelper;

  /// Constructor
  BudgetRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, BudgetEntity>> getBudget(int id) async {
    try {
      final db = await databaseHelper.database;
      final results =
          await db.query('budgets', where: 'id = ?', whereArgs: [id]);

      if (results.isEmpty) {
        return const Left(DatabaseFailure('Budget not found'));
      }

      final model = BudgetModel.fromMap(results.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get budget: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, BudgetEntity>> createBudget(
      BudgetEntity budget) async {
    try {
      final db = await databaseHelper.database;
      final model = BudgetModel.fromEntity(budget);
      final map = model.toMap();

      final id = await db.insert('budgets', map);
      final createdBudget = budget.copyWith(id: id);
      return Right(createdBudget);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to create budget: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, BudgetEntity>> updateBudget(
      BudgetEntity budget) async {
    try {
      if (budget.id == null) {
        return const Left(
            ValidationFailure('Budget ID is required for update'));
      }

      final db = await databaseHelper.database;
      final model = BudgetModel.fromEntity(budget);
      final map = model.toMap();

      final rowsAffected = await db.update(
        'budgets',
        map,
        where: 'id = ?',
        whereArgs: [budget.id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Budget not found'));
      }

      return Right(budget);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to update budget: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBudget(int id) async {
    try {
      final db = await databaseHelper.database;
      final rowsAffected =
          await db.delete('budgets', where: 'id = ?', whereArgs: [id]);

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Budget not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to delete budget: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<BudgetEntity>>> getBudgetsByUser(
      int userId) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'budgets',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );

      final budgets =
          results.map((map) => BudgetModel.fromMap(map).toEntity()).toList();
      return Right(budgets);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get budgets: ${e.toString()}'));
    }
  }
}
