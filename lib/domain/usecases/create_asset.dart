import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_user_repository.dart';

class CreateAsset implements UseCase<void, Asset> {
  final IUserRepository repository;

  CreateAsset(this.repository);

  @override
  Future<Either<Failure, void>> call(Asset asset) async {
    return await repository.createAsset(asset);
  }
}
