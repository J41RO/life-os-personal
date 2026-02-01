import 'package:dartz/dartz.dart';
import 'package:life_os_finance/core/error/failures.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/domain/repositories/i_budget_repository.dart';

class CalculateRetroactiveHistoryUseCase {
  final IBudgetRepository repository;

  CalculateRetroactiveHistoryUseCase(this.repository);

  Future<Either<Failure, List<BudgetPeriodHistory>>> call(Budget budget) async {
    return await repository.generateHistoricalPeriods(budget.id);
  }
}
