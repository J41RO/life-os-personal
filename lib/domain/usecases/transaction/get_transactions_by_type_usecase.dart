import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/errors/failures.dart';

/// Use case to get transactions by type
class GetTransactionsByTypeUseCase {
  /// The transaction repository
  final TransactionRepository repository;

  /// Constructor
  GetTransactionsByTypeUseCase(this.repository);

  /// Executes the use case
  Future<Either<Failure, List<TransactionEntity>>> call(
      GetTransactionsByTypeParams params) async {
    return await repository.getTransactionsByType(params.userId, params.type);
  }
}

/// Parameters for getting transactions by type
class GetTransactionsByTypeParams extends Equatable {
  /// The user ID to filter by
  final int userId;

  /// The transaction type to filter by (e.g., 'income', 'expense')
  final String type;

  /// Constructor
  const GetTransactionsByTypeParams({
    required this.userId,
    required this.type,
  });

  @override
  List<Object> get props => [userId, type];
}
