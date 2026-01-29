import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/user_entity.dart';
import '../../repositories/user_repository.dart';
import 'package:uuid/uuid.dart';

class GenerateUserIdentityUseCase {
  final UserRepository repository;

  GenerateUserIdentityUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(UserEntity user) async {
    if (user.uuid != null && user.uuid!.isNotEmpty) {
      return Right(user);
    }

    final newUuid = const Uuid().v4();
    final updatedUser = user.copyWith(uuid: newUuid);

    // Persist the change
    return await repository.updateUser(updatedUser);
  }
}
