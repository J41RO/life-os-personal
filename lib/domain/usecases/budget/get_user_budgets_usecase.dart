import 'package:dartz/dartz.dart';
import '../../entities/budget_entity.dart';
import '../../repositories/budget_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for fetching user budgets
class GetUserBudgetsUseCase {
  /// Budget Repository
  final BudgetRepository repository;

  /// Constructor
  GetUserBudgetsUseCase(this.repository);

  /// Execute use case
  Future<Either<Failure, List<BudgetEntity>>> call({
    required int userId,
    String? period,
    bool activeOnly = true,
  }) async {
    final result = await repository.getBudgetsByUser(userId);

    return result.map((budgets) {
      var filtered = budgets;

      if (activeOnly) {
        filtered = filtered.where((b) => b.isActive).toList();
      }

      if (period != null) {
        filtered = filtered.where((b) => b.period == period).toList();
      }

      return filtered;
    });
  }
}
