import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';
import '../models/budget_model.dart';

/// Implementation of [BudgetRepository] using a local data source.
class BudgetRepositoryImpl implements BudgetRepository {
  /// The local data source for budget data.
  final BudgetLocalDataSource localDataSource;

  /// Creates a [BudgetRepositoryImpl].
  BudgetRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, BudgetEntity>> createBudget(
    BudgetEntity budget,
  ) async {
    try {
      final budgetModel = BudgetModel.fromEntity(budget);
      final result = await localDataSource.createBudget(budgetModel);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BudgetEntity>>> getMonthlyBudgets({
    required int userId,
    required int year,
    required int month,
  }) async {
    try {
      final result = await localDataSource.getMonthlyBudgets(
        userId,
        year,
        month,
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BudgetEntity?>> getBudgetByCategory({
    required int userId,
    required int categoryId,
    required int year,
    required int month,
  }) async {
    try {
      final result = await localDataSource.getBudgetByCategory(
        userId,
        categoryId,
        year,
        month,
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BudgetEntity>> updateBudget(
    BudgetEntity budget,
  ) async {
    try {
      final budgetModel = BudgetModel.fromEntity(budget);
      final result = await localDataSource.updateBudget(budgetModel);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBudget(int budgetId) async {
    try {
      await localDataSource.deleteBudget(budgetId);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, double>>> calculateBudgetSummary({
    required int userId,
    required int year,
    required int month,
  }) async {
    try {
      final result = await localDataSource.calculateBudgetSummary(
        userId,
        year,
        month,
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
