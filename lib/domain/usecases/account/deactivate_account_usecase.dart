import 'package:dartz/dartz.dart';
import '../../entities/account_entity.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para desactivar una cuenta
class DeactivateAccountUseCase {
  /// Repositorio de cuentas
  final AccountRepository repository;

  /// Constructor
  DeactivateAccountUseCase(this.repository);

  /// Desactiva una cuenta (soft delete)
  ///
  /// No elimina la cuenta físicamente, solo la marca como inactiva.
  /// Esto preserva el historial de transacciones.
  Future<Either<Failure, AccountEntity>> call({
    required int accountId,
  }) async {
    // Obtener cuenta
    final accountResult = await repository.getAccount(accountId);

    return await accountResult.fold(
      (failure) => Left(failure),
      (account) async {
        if (!account.isActive) {
          return const Left(
            ValidationFailure('Account is already inactive'),
          );
        }

        // Desactivar
        final updatedAccount = account.copyWith(
          isActive: false,
          updatedAt: DateTime.now(),
        );

        return await repository.updateAccount(updatedAccount);
      },
    );
  }
}
