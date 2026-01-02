import 'package:dartz/dartz.dart';
import '../../repositories/budget_repository.dart';
import '../../repositories/transaction_repository.dart';
import '../../../core/errors/failures.dart';
import 'get_budget_progress_usecase.dart';

/// Alert model for budget status
class BudgetAlert {
  /// Budget ID
  final int budgetId;

  /// Category name (placeholder currently)
  final String categoryName;

  /// Amount spent
  final double spent;

  /// Total budget
  final double budget;

  /// Percentage used
  final double percentageUsed;

  /// Budget status
  final BudgetStatus status;

  /// Constructor
  BudgetAlert({
    required this.budgetId,
    required this.categoryName,
    required this.spent,
    required this.budget,
    required this.percentageUsed,
    required this.status,
  });
}

/// UseCase for checking budget alerts
class CheckBudgetAlertUseCase {
  /// Budget Repository
  final BudgetRepository budgetRepository;

  /// Transaction Repository
  final TransactionRepository transactionRepository;

  /// Constructor
  CheckBudgetAlertUseCase({
    required this.budgetRepository,
    required this.transactionRepository,
  });

  /// Execute use case
  Future<Either<Failure, List<BudgetAlert>>> call({
    required int userId,
  }) async {
    // Obtener presupuestos activos del usuario
    final budgetsResult = await budgetRepository.getBudgetsByUser(userId);

    return await budgetsResult.fold(
      (failure) => Left(failure),
      (budgets) async {
        final activeBudgets = budgets.where((b) => b.isActive).toList();
        final alerts = <BudgetAlert>[];

        // Verificar cada presupuesto
        for (final budget in activeBudgets) {
          final progressUseCase = GetBudgetProgressUseCase(
            budgetRepository: budgetRepository,
            transactionRepository: transactionRepository,
          );

          if (budget.id != null) {
            final progressResult = await progressUseCase(budgetId: budget.id!);

            progressResult.fold(
              (failure) => null, // Ignorar errores individuales
              (progress) {
                // Solo agregar si hay warning o excedido
                if (progress.status == BudgetStatus.warning ||
                    progress.status == BudgetStatus.exceeded) {
                  alerts.add(BudgetAlert(
                    budgetId: budget.id!,
                    categoryName:
                        'Category', // En producción, obtener nombre real
                    spent: progress.spent,
                    budget: budget.amount,
                    percentageUsed: progress.percentageUsed,
                    status: progress.status,
                  ));
                }
              },
            );
          }
        }

        return Right(alerts);
      },
    );
  }
}
