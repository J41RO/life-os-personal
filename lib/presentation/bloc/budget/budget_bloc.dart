import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/budget/calculate_budget_summary_usecase.dart';
import '../../../../domain/usecases/budget/create_or_update_budget_usecase.dart';
import '../../../../domain/usecases/budget/delete_budget_usecase.dart';
import '../../../../domain/usecases/budget/get_monthly_budgets_usecase.dart';
import '../../../../domain/entities/budget_entity.dart';
import '../../../../domain/usecases/budget/copy_budgets_from_previous_month_usecase.dart';
import 'budget_event.dart';
import 'budget_state.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// Bloc for managing budget state
class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  /// Use case to get monthly budgets
  final GetMonthlyBudgetsUseCase getMonthlyBudgets;

  /// Use case to create or update budget
  final CreateOrUpdateBudgetUseCase createOrUpdateBudget;

  /// Use case to delete budget
  final DeleteBudgetUseCase deleteBudget;

  /// Use case to calculate budget summary
  final CalculateBudgetSummaryUseCase calculateBudgetSummary;

  /// Use case to copy budgets from previous month
  final CopyBudgetsFromPreviousMonthUseCase copyBudgetsFromPreviousMonth;

  /// SharedPreferences for persisting local state (like seen notifications)
  final SharedPreferences sharedPreferences;

  static const String _seenNotificationsKey = 'budget_alerts_seen_keys';

  /// Constructor
  BudgetBloc({
    required this.getMonthlyBudgets,
    required this.createOrUpdateBudget,
    required this.deleteBudget,
    required this.calculateBudgetSummary,
    required this.copyBudgetsFromPreviousMonth,
    required this.sharedPreferences,
  }) : super(BudgetInitial()) {
    on<GetMonthlyBudgetsEvent>(_onGetMonthlyBudgets);
    on<CreateOrUpdateBudgetEvent>(_onCreateOrUpdateBudget);
    on<DeleteBudgetEvent>(_onDeleteBudget);
    on<CalculateBudgetSummaryEvent>(_onCalculateBudgetSummary);
    on<MarkBudgetNotificationAsSeenEvent>(_onMarkNotificationAsSeen);
    on<CopyBudgetsEvent>(_onCopyBudgets);
  }

// ... (existing methods until _onMarkNotificationAsSeen)

  Future<void> _onCopyBudgets(
    CopyBudgetsEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(BudgetLoading());

    final result = await copyBudgetsFromPreviousMonth(
      CopyBudgetsParams(
        userId: event.userId,
        targetYear: event.year,
        targetMonth: event.month,
      ),
    );

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (createdBudgets) {
        if (createdBudgets.isEmpty) {
          emit(const BudgetActionSuccess(
              'No se encontraron presupuestos en el mes anterior o ya existen.'));
        } else {
          emit(BudgetActionSuccess(
              '${createdBudgets.length} presupuestos copiados exitosamente'));
        }
        // Refresh list
        add(GetMonthlyBudgetsEvent(
          userId: event.userId,
          year: event.year,
          month: event.month,
        ));
      },
    );
  }

  Future<void> _onGetMonthlyBudgets(
    GetMonthlyBudgetsEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(BudgetLoading());

    final budgetsResult = await getMonthlyBudgets(
      userId: event.userId,
      year: event.year,
      month: event.month,
    );

    await budgetsResult.fold(
      (failure) async => emit(BudgetError(failure.message)),
      (budgets) async {
        // After fetching budgets, fetch summary
        final summaryResult = await calculateBudgetSummary(
          userId: event.userId,
          year: event.year,
          month: event.month,
        );

        final seenKeys =
            sharedPreferences.getStringList(_seenNotificationsKey) ?? [];

        summaryResult.fold(
          (failure) => emit(BudgetError(failure.message)),
          (summary) => emit(
            BudgetLoaded(
              budgets: budgets,
              totalBudgeted: summary['totalBudgeted'] ?? 0.0,
              totalSpent: summary['totalSpent'] ?? 0.0,
              seenNotificationKeys: seenKeys,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onCreateOrUpdateBudget(
    CreateOrUpdateBudgetEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(BudgetLoading());

    final result = await createOrUpdateBudget(
      userId: event.userId,
      categoryId: event.categoryId,
      amount: event.amount,
      month: event.month,
      year: event.year,
    );

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (_) =>
          emit(const BudgetActionSuccess('Presupuesto guardado exitosamente')),
    );
  }

  Future<void> _onDeleteBudget(
    DeleteBudgetEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(BudgetLoading());

    final result = await deleteBudget(event.budgetId);

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (_) =>
          emit(const BudgetActionSuccess('Presupuesto eliminado exitosamente')),
    );
  }

  Future<void> _onCalculateBudgetSummary(
    CalculateBudgetSummaryEvent event,
    Emitter<BudgetState> emit,
  ) async {
    add(GetMonthlyBudgetsEvent(
      userId: event.userId,
      year: event.year,
      month: event.month,
    ));
  }

  Future<void> _onMarkNotificationAsSeen(
    MarkBudgetNotificationAsSeenEvent event,
    Emitter<BudgetState> emit,
  ) async {
    if (state is BudgetLoaded) {
      final loadedState = state as BudgetLoaded;

      // Assume the current month/year context is implied by the current state's budgets
      // Ideally the event should carry date context, but we can look up the budget.
      // To be safe and simple, we'll iterate the current budgets to find the matching ID and date.

      // However, `BudgetEntity` has month/year.
      BudgetEntity budget;
      try {
        budget = loadedState.budgets.firstWhere((b) => b.id == event.budgetId);
      } catch (_) {
        // Budget not found, ignoring mark as seen
        return;
      }

      final key = "${event.budgetId}_${budget.year}_${budget.month}";

      final currentSeen =
          sharedPreferences.getStringList(_seenNotificationsKey) ?? [];

      if (!currentSeen.contains(key)) {
        final newSeen = List<String>.from(currentSeen)..add(key);
        await sharedPreferences.setStringList(_seenNotificationsKey, newSeen);

        emit(BudgetLoaded(
          budgets: loadedState.budgets,
          totalBudgeted: loadedState.totalBudgeted,
          totalSpent: loadedState.totalSpent,
          seenNotificationKeys: newSeen,
        ));
      }
    }
  }
}
