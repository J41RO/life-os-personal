import 'package:dartz/dartz.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para calcular el balance total de todas las cuentas
class GetTotalBalanceUseCase {
  /// Repositorio de cuentas
  final AccountRepository repository;

  /// Constructor
  GetTotalBalanceUseCase(this.repository);

  /// Calcula el balance total de todas las cuentas activas
  ///
  /// Parámetros:
  /// - userId: ID del usuario
  /// - includeInactive: Si true, incluye cuentas inactivas en el cálculo
  ///
  /// Returns:
  /// - Right(double): Total balance
  /// - Left(Failure): Error al obtener cuentas
  Future<Either<Failure, double>> call({
    required int userId,
    bool includeInactive = false,
  }) async {
    final accountsResult = includeInactive
        ? await repository.getAccountsByUser(userId)
        : await repository.getActiveAccounts(userId);

    return accountsResult.fold(
      (failure) => Left(failure),
      (accounts) {
        if (accounts.isEmpty) {
          return const Right(0.0);
        }

        final total = accounts.fold<double>(
          0.0,
          (sum, account) => sum + account.balance,
        );

        return Right(total);
      },
    );
  }
}
