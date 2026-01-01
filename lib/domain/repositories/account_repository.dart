import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/account_entity.dart';

/// Repository interface para operaciones de Cuenta
abstract class AccountRepository {
  /// Obtiene una cuenta por su ID
  Future<Either<Failure, AccountEntity>> getAccount(int id);

  /// Crea una nueva cuenta
  Future<Either<Failure, AccountEntity>> createAccount(AccountEntity account);

  /// Actualiza una cuenta existente
  Future<Either<Failure, AccountEntity>> updateAccount(AccountEntity account);

  /// Elimina una cuenta por su ID
  Future<Either<Failure, void>> deleteAccount(int id);

  /// Obtiene todas las cuentas de un usuario
  Future<Either<Failure, List<AccountEntity>>> getAccountsByUser(int userId);

  /// Obtiene solo las cuentas activas de un usuario
  Future<Either<Failure, List<AccountEntity>>> getActiveAccounts(int userId);

  /// Actualiza el balance de una cuenta
  Future<Either<Failure, AccountEntity>> updateBalance(
    int accountId,
    double newBalance,
  );
}
