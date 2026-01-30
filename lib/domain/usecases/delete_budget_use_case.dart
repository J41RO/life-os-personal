import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/i_budget_repository.dart';

class DeleteBudgetUseCase {
  final IBudgetRepository repository;

  DeleteBudgetUseCase(this.repository);

  Future<Either<Failure, void>> call(String budgetId) async {
    return await repository.deleteBudget(budgetId);
  }
}
