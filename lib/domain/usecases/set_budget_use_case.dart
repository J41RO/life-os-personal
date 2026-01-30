import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';
import '../repositories/i_budget_repository.dart';

class SetBudgetUseCase {
  final IBudgetRepository repository;

  SetBudgetUseCase(this.repository);

  Future<Either<Failure, void>> call(Budget budget) async {
    return await repository.setBudget(budget);
  }
}
