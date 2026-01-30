import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/i_user_repository.dart';

class UpdateAccountBalanceParams {
  final String accountId;
  final double newBalance;

  UpdateAccountBalanceParams({
    required this.accountId,
    required this.newBalance,
  });
}

class UpdateAccountBalanceUseCase
    implements UseCase<void, UpdateAccountBalanceParams> {
  final IUserRepository repository;

  UpdateAccountBalanceUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(UpdateAccountBalanceParams params) async {
    return await repository.updateAccountBalance(
      params.accountId,
      params.newBalance,
    );
  }
}
