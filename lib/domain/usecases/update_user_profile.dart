import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/i_user_repository.dart';

class UpdateUserProfile implements UseCase<void, UserProfile> {
  final IUserRepository repository;

  UpdateUserProfile(this.repository);

  @override
  Future<Either<Failure, void>> call(UserProfile profile) async {
    return await repository.saveUser(profile);
  }
}
