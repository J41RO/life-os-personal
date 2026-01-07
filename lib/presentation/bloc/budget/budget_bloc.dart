import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/budget/calculate_budget_summary_usecase.dart';
import '../../../../domain/usecases/budget/create_or_update_budget_usecase.dart';
import '../../../../domain/usecases/budget/delete_budget_usecase.dart';
import '../../../../domain/usecases/budget/get_monthly_budgets_usecase.dart';
import 'budget_event.dart';
import 'budget_state.dart';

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

  /// Constructor
  BudgetBloc({
    required this.getMonthlyBudgets,
    required this.createOrUpdateBudget,
    required this.deleteBudget,
    required this.calculateBudgetSummary,
  }) : super(BudgetInitial()) {
    on<GetMonthlyBudgetsEvent>(_onGetMonthlyBudgets);
    on<CreateOrUpdateBudgetEvent>(_onCreateOrUpdateBudget);
    on<DeleteBudgetEvent>(_onDeleteBudget);
    on<CalculateBudgetSummaryEvent>(_onCalculateBudgetSummary);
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

        summaryResult.fold(
          (failure) => emit(BudgetError(failure.message)),
          (summary) => emit(
            BudgetLoaded(
              budgets: budgets,
              totalBudgeted: summary['totalBudgeted'] ?? 0.0,
              totalSpent: summary['totalSpent'] ?? 0.0,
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
    // This event might be redundant if GetMonthlyBudgets already includes summary,
    // but useful if we need to refresh only the summary.
    // implementing it similar to GetMonthlyBudgets but assuming current budgets state if possible.
    // For simplicity, let's fetch budgets again to ensure consistency.
    add(GetMonthlyBudgetsEvent(
      userId: event.userId,
      year: event.year,
      month: event.month,
    ));
  }
}
