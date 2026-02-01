import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/i_user_repository.dart';

/// Caso de uso para eliminar un activo del registro patrimonial.
/// Acción destructiva que remueve el activo de la base de datos local.
class DeleteAssetUseCase {
  final IUserRepository repository;

  DeleteAssetUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteAsset(id);
  }
}
