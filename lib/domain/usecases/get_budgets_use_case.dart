import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_budget_repository.dart';

class GetBudgetsUseCase {
  final IBudgetRepository repository;

  GetBudgetsUseCase(this.repository);

  Future<Either<Failure, List<Budget>>> call(String userId) async {
    return await repository.getBudgets(userId);
  }
}
