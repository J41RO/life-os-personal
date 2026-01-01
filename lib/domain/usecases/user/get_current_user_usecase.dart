import 'package:dartz/dartz.dart';
import '../../entities/user_entity.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para obtener el usuario actual
///
/// Obtiene el usuario actual del sistema. En una app de finanzas
/// personales, típicamente solo hay un usuario activo.
class GetCurrentUserUseCase {
  /// Repositorio de usuarios
  final UserRepository repository;

  /// Constructor con dependencia del repositorio
  GetCurrentUserUseCase(this.repository);

  /// Ejecuta el caso de uso
  ///
  /// Returns:
  /// - Right(UserEntity): Si hay un usuario actual
  /// - Left(Failure): Si no hay usuario o hay error
  Future<Either<Failure, UserEntity>> call() async {
    final result = await repository.getCurrentUser();

    return result.fold(
      (failure) => Left(failure),
      (user) {
        if (user == null) {
          return const Left(
            ValidationFailure('No user found. Please create a profile.'),
          );
        }
        return Right(user);
      },
    );
  }
}
