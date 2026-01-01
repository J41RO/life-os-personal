import 'package:dartz/dartz.dart';
import '../../entities/account_entity.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para obtener todas las cuentas de un usuario
class GetUserAccountsUseCase {
  /// Repositorio de cuentas
  final AccountRepository repository;

  /// Constructor
  GetUserAccountsUseCase(this.repository);

  /// Obtiene todas las cuentas del usuario
  ///
  /// Parámetros:
  /// - userId: ID del usuario
  /// - activeOnly: Si true, solo retorna cuentas activas
  Future<Either<Failure, List<AccountEntity>>> call({
    required int userId,
    bool activeOnly = false,
  }) async {
    if (activeOnly) {
      return await repository.getActiveAccounts(userId);
    }

    return await repository.getAccountsByUser(userId);
  }
}
