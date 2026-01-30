import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/repositories/i_budget_repository.dart';
import '../datasources/local/i_user_local_data_source.dart';

class BudgetRepositoryImpl implements IBudgetRepository {
  final IUserLocalDataSource localDataSource;

  BudgetRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, void>> setBudget(Budget budget) async {
    try {
      await localDataSource.saveBudget(budget);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<Budget>>> getBudgets(String userId) async {
    try {
      final budgets = await localDataSource.getBudgets(userId);
      return Right(budgets);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteBudget(String budgetId) async {
    try {
      await localDataSource.deleteBudget(budgetId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, double>> getActualExpenseForCategory(
    String userId,
    String categoryId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final expense = await localDataSource.getActualExpenseForCategory(
        userId,
        categoryId,
        startDate,
        endDate,
      );
      return Right(expense);
    } catch (e) {
      return Left(CacheFailure());
    }
  }
}
