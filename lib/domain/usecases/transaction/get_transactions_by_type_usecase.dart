import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/errors/failures.dart';

/// Use case to get transactions by type
class GetTransactionsByTypeUseCase {
  final TransactionRepository repository;

  GetTransactionsByTypeUseCase(this.repository);

  Future<Either<Failure, List<TransactionEntity>>> call(
      GetTransactionsByTypeParams params) async {
    return await repository.getTransactionsByType(params.userId, params.type);
  }
}

class GetTransactionsByTypeParams extends Equatable {
  final int userId;
  final String type;

  const GetTransactionsByTypeParams({
    required this.userId,
    required this.type,
  });

  @override
  List<Object> get props => [userId, type];
}
