import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/payee_repository.dart';
import '../../entities/payee_entity.dart';

class CreatePayeeUseCase {
  final PayeeRepository repository;

  CreatePayeeUseCase(this.repository);

  Future<Either<Failure, PayeeEntity>> call(PayeeEntity payee) async {
    return await repository.createPayee(payee);
  }
}
