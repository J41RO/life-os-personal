import 'package:dartz/dartz.dart';
import '../../entities/account_entity.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para crear una nueva cuenta
class CreateAccountUseCase {
  /// Repositorio de cuentas
  final AccountRepository repository;

  /// Constructor
  CreateAccountUseCase(this.repository);

  /// Crea una nueva cuenta bancaria
  ///
  /// Validaciones:
  /// - Nombre no vacío y único por usuario
  /// - Balance inicial >= 0
  /// - Tipo válido (bank, cash, credit, savings, investment)
  Future<Either<Failure, AccountEntity>> call({
    required int userId,
    required String name,
    required String type,
    required double initialBalance,
    required String currency,
    String? icon,
    String? color,
  }) async {
    // Validar nombre
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Account name cannot be empty'));
    }

    if (name.length < 2) {
      return const Left(
        ValidationFailure('Account name must be at least 2 characters'),
      );
    }

    // Validar balance
    if (initialBalance < 0) {
      return const Left(
        ValidationFailure('Initial balance cannot be negative'),
      );
    }

    // Validar tipo
    const validTypes = ['bank', 'cash', 'credit', 'savings', 'investment'];
    if (!validTypes.contains(type)) {
      return const Left(ValidationFailure('Invalid account type'));
    }

    // Verificar nombre único
    final accountsResult = await repository.getAccountsByUser(userId);

    return await accountsResult.fold(
      (failure) => Left(failure),
      (accounts) async {
        final nameExists = accounts.any(
          (account) => account.name.toLowerCase() == name.trim().toLowerCase(),
        );

        if (nameExists) {
          return const Left(
            ValidationFailure('Account name already exists for this user'),
          );
        }

        // Crear cuenta
        final now = DateTime.now();
        final account = AccountEntity(
          userId: userId,
          name: name.trim(),
          type: type,
          balance: initialBalance,
          initialBalance: initialBalance,
          currency: currency,
          icon: icon,
          color: color,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        );

        return await repository.createAccount(account);
      },
    );
  }
}
