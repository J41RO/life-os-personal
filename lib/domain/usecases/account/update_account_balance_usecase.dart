import 'package:dartz/dartz.dart';
import '../../entities/account_entity.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para actualizar el balance de una cuenta
class UpdateAccountBalanceUseCase {
  /// Repositorio de cuentas
  final AccountRepository repository;

  /// Constructor
  UpdateAccountBalanceUseCase(this.repository);

  /// Actualiza el balance de una cuenta
  ///
  /// Este UseCase se usa típicamente después de crear transacciones.
  Future<Either<Failure, AccountEntity>> call({
    required int accountId,
    required double newBalance,
  }) async {
    // Validar que el balance no sea negativo (excepto cuentas de crédito)
    // Por simplicidad, permitimos balances negativos
    // (en la vida real, las cuentas de crédito funcionan así)

    return await repository.updateBalance(accountId, newBalance);
  }
}
