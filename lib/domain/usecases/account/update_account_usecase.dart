import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/account_entity.dart';
import '../../repositories/account_repository.dart';

/// Use case para actualizar una cuenta existente
class UpdateAccountUseCase {
  /// The repository to interact with
  final AccountRepository repository;

  /// Constructor
  UpdateAccountUseCase(this.repository);

  /// Executes the use case
  Future<Either<Failure, AccountEntity>> call(AccountEntity account) async {
    // Validaciones básicas de negocio
    if (account.name.trim().isEmpty) {
      return const Left(
          ValidationFailure('El nombre de la cuenta no puede estar vacío'));
    }

    if (account.initialBalance < 0) {
      return const Left(
          ValidationFailure('El balance inicial no puede ser negativo'));
    }

    return repository.updateAccount(account);
  }
}
