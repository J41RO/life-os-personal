import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../data/datasources/local/i_user_local_data_source.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/repositories/i_debt_repository.dart';

/// Implementación concreta del repositorio de deudas.
/// Orquesta la comunicación entre el dominio y el DataSource local de Drift.
class DebtRepositoryImpl implements IDebtRepository {
  final IUserLocalDataSource localDataSource;

  DebtRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Liability>>> getDebts(String userId) async {
    try {
      final liabilities = await localDataSource.getLiabilities(userId);
      return Right(liabilities);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveDebt(Liability debt, String userId) async {
    try {
      await localDataSource.saveLiability(debt, userId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteDebt(String id) async {
    try {
      await localDataSource.deleteLiability(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateDebtBalance(
    String id,
    double newRemainingAmount,
  ) async {
    try {
      await localDataSource.updateLiabilityBalance(id, newRemainingAmount);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }
}
