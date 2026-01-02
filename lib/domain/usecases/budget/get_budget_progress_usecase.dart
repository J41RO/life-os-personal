import 'package:dartz/dartz.dart';
import '../../entities/budget_entity.dart';
import '../../repositories/budget_repository.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/errors/failures.dart';

/// Status of the budget based on usage
enum BudgetStatus {
  /// Usage < 80%
  ok,

  /// Usage between 80% and 100%
  warning,

  /// Usage > 100%
  exceeded,
}

/// Helper class to hold budget progress details
class BudgetProgress {
  /// The budget entity
  final BudgetEntity budget;

  /// Total amount spent
  final double spent;

  /// Amount remaining
  final double remaining;

  /// Percentage of budget used
  final double percentageUsed;

  /// Status of the budget
  final BudgetStatus status;

  /// Constructor
  BudgetProgress({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.percentageUsed,
    required this.status,
  });
}

/// UseCase for calculating budget progress
class GetBudgetProgressUseCase {
  /// Budget Repository
  final BudgetRepository budgetRepository;

  /// Transaction Repository
  final TransactionRepository transactionRepository;

  /// Constructor
  GetBudgetProgressUseCase({
    required this.budgetRepository,
    required this.transactionRepository,
  });

  /// Execute use case
  Future<Either<Failure, BudgetProgress>> call({
    required int budgetId,
  }) async {
    // Obtener presupuesto
    final budgetResult = await budgetRepository.getBudget(budgetId);

    return await budgetResult.fold(
      (failure) => Left(failure),
      (budget) async {
        // Obtener transacciones de la categoría en el período
        final transactionsResult = await transactionRepository
            .getTransactionsByCategory(budget.categoryId);

        return transactionsResult.fold(
          (failure) => Left(failure),
          (transactions) {
            // Filtrar por rango de fechas del presupuesto
            final relevantTransactions = transactions.where((t) {
              return t.transactionDate.isAfter(budget.startDate) &&
                  t.transactionDate.isBefore(budget.endDate) &&
                  t.type == 'expense'; // Solo gastos
            });

            // Calcular total gastado
            final spent = relevantTransactions.fold<double>(
              0.0,
              (sum, t) => sum + t.amount,
            );

            final remaining = budget.amount - spent;
            final percentageUsed = (spent / budget.amount) * 100;

            // Determinar estado
            BudgetStatus status;
            if (percentageUsed >= 100) {
              status = BudgetStatus.exceeded;
            } else if (percentageUsed >= 80) {
              status = BudgetStatus.warning;
            } else {
              status = BudgetStatus.ok;
            }

            return Right(BudgetProgress(
              budget: budget,
              spent: spent,
              remaining: remaining,
              percentageUsed: percentageUsed,
              status: status,
            ));
          },
        );
      },
    );
  }
}
