import 'package:dartz/dartz.dart';
import '../../entities/user_entity.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para actualizar el perfil del usuario
///
/// Actualiza la información del usuario con validaciones.
class UpdateUserProfileUseCase {
  /// Repositorio de usuarios
  final UserRepository repository;

  /// Constructor con dependencia del repositorio
  UpdateUserProfileUseCase(this.repository);

  /// Ejecuta el caso de uso
  ///
  /// Parámetros:
  /// - userId: ID del usuario a actualizar
  /// - fullName: Nuevo nombre (opcional)
  /// - birthDate: Nueva fecha de nacimiento (opcional)
  /// - country: Nuevo país (opcional)
  /// - currency: Nueva moneda (opcional)
  ///
  /// Returns:
  /// - Right(UserEntity): Usuario actualizado
  /// - Left(Failure): Error de validación o actualización
  Future<Either<Failure, UserEntity>> call({
    required int userId,
    String? fullName,
    DateTime? birthDate,
    String? country,
    String? currency,
    bool? isBudgetAlertsEnabled,
  }) async {
    // Obtener usuario actual
    final getUserResult = await repository.getUser(userId);

    return await getUserResult.fold(
      (failure) => Left(failure),
      (currentUser) async {
        // Validaciones
        if (fullName != null) {
          if (fullName.trim().isEmpty) {
            return const Left(ValidationFailure('Full name cannot be empty'));
          }
          if (fullName.length < 2) {
            return const Left(
              ValidationFailure('Full name must be at least 2 characters'),
            );
          }
        }

        if (birthDate != null) {
          final age = DateTime.now().year - birthDate.year;
          if (age < 13) {
            return const Left(
                ValidationFailure('User must be at least 13 years old'));
          }
          if (birthDate.isAfter(DateTime.now())) {
            return const Left(
              ValidationFailure('Birth date cannot be in the future'),
            );
          }
        }

        // Crear usuario actualizado
        final updatedUser = currentUser.copyWith(
          fullName: fullName?.trim(),
          birthDate: birthDate,
          country: country,
          currency: currency,
          isBudgetAlertsEnabled: isBudgetAlertsEnabled,
          updatedAt: DateTime.now(),
        );

        return await repository.updateUser(updatedUser);
      },
    );
  }
}
