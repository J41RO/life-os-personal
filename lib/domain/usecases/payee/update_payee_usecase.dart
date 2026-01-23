import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/payee_entity.dart';
import '../../repositories/payee_repository.dart';

class UpdatePayeeUseCase {
  final PayeeRepository repository;

  UpdatePayeeUseCase(this.repository);

  Future<Either<Failure, PayeeEntity>> call(PayeeEntity payee) async {
    return await repository.updatePayee(payee);
  }
}
