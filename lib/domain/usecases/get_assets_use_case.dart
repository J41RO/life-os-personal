import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_user_repository.dart';

/// Caso de uso para obtener la lista de todos los activos (bienes) del usuario.
/// Proporciona la base para el cálculo del patrimonio bruto.
class GetAssetsUseCase {
  final IUserRepository repository;

  GetAssetsUseCase(this.repository);

  Future<Either<Failure, List<Asset>>> call() async {
    return await repository.getAssets();
  }
}
