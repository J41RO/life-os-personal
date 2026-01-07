import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/account_repository.dart';

/// Use case para eliminar una cuenta por su ID
class DeleteAccountUseCase {
  /// The repository to interact with
  final AccountRepository repository;

  /// Constructor
  DeleteAccountUseCase(this.repository);

  /// Executes the use case
  Future<Either<Failure, void>> call(int accountId) async {
    return repository.deleteAccount(accountId);
  }
}
