import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/payee_repository.dart';

class DeletePayeeUseCase {
  final PayeeRepository repository;

  DeletePayeeUseCase(this.repository);

  Future<Either<Failure, void>> call(int payeeId) async {
    return await repository.deletePayee(payeeId);
  }
}
