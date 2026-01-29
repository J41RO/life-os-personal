import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_user_repository.dart';

class CreateAccountUseCase implements UseCase<void, Account> {
  final IUserRepository repository;

  CreateAccountUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(Account params) async {
    return await repository.createAccount(params);
  }
}
