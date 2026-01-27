import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/payee_repository.dart';
import '../../entities/payee_entity.dart';

class GetPayeesUseCase {
  final PayeeRepository repository;

  GetPayeesUseCase(this.repository);

  Future<Either<Failure, List<PayeeEntity>>> call(int userId) async {
    return await repository.getPayeesByUser(userId);
  }
}
