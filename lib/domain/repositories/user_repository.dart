import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';

/// Repository interface para operaciones de Usuario
///
/// Define el contrato que debe cumplir cualquier implementación
/// de acceso a datos de usuarios.
abstract class UserRepository {
  /// Obtiene un usuario por su ID
  Future<Either<Failure, UserEntity>> getUser(int id);

  /// Crea un nuevo usuario
  Future<Either<Failure, UserEntity>> createUser(UserEntity user);

  /// Actualiza un usuario existente
  Future<Either<Failure, UserEntity>> updateUser(UserEntity user);

  /// Elimina un usuario por su ID
  Future<Either<Failure, void>> deleteUser(int id);

  /// Obtiene el usuario actual (si existe)
  Future<Either<Failure, UserEntity?>> getCurrentUser();
}
