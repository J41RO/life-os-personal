import 'package:dartz/dartz.dart';
import '../../entities/user_entity.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para crear un nuevo usuario
///
/// Valida los datos y crea un nuevo usuario en el sistema.
class CreateUserUseCase {
  /// Repositorio de usuarios
  final UserRepository repository;

  /// Constructor con dependencia del repositorio
  CreateUserUseCase(this.repository);

  /// Ejecuta el caso de uso
  ///
  /// Parámetros requeridos:
  /// - fullName: Nombre completo del usuario
  /// - birthDate: Fecha de nacimiento
  /// - country: País del usuario
  /// - currency: Moneda predeterminada
  ///
  /// Returns:
  /// - Right(UserEntity): Usuario creado exitosamente
  /// - Left(Failure): Error de validación o creación
  Future<Either<Failure, UserEntity>> call({
    required String fullName,
    required DateTime birthDate,
    required String country,
    required String currency,
  }) async {
    // Validaciones
    if (fullName.trim().isEmpty) {
      return const Left(ValidationFailure('Full name cannot be empty'));
    }

    if (fullName.length < 2) {
      return const Left(
          ValidationFailure('Full name must be at least 2 characters'));
    }

    final age = DateTime.now().year - birthDate.year;
    if (age < 13) {
      return const Left(
          ValidationFailure('User must be at least 13 years old'));
    }

    if (birthDate.isAfter(DateTime.now())) {
      return const Left(
          ValidationFailure('Birth date cannot be in the future'));
    }

    // Verificar si ya existe un usuario
    final currentUserResult = await repository.getCurrentUser();
    final userExists = currentUserResult.fold(
      (failure) => false,
      (user) => user != null,
    );

    if (userExists) {
      return const Left(
        ValidationFailure('User already exists. Only one user per app.'),
      );
    }

    // Crear usuario
    final now = DateTime.now();
    final user = UserEntity(
      fullName: fullName.trim(),
      birthDate: birthDate,
      country: country,
      currency: currency,
      createdAt: now,
      updatedAt: now,
    );

    return await repository.createUser(user);
  }
}
