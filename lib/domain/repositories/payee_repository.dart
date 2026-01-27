import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/payee_entity.dart';

abstract class PayeeRepository {
  Future<Either<Failure, List<PayeeEntity>>> getPayeesByUser(int userId);
  Future<Either<Failure, PayeeEntity>> createPayee(PayeeEntity payee);
  Future<Either<Failure, PayeeEntity>> updatePayee(PayeeEntity payee);
  Future<Either<Failure, void>> deletePayee(int payeeId);
}
