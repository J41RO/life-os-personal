import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/budget/create_budget_usecase.dart';
import '../../../domain/usecases/budget/get_user_budgets_usecase.dart';
import '../../../domain/usecases/budget/get_budget_progress_usecase.dart';
import '../../../domain/usecases/budget/check_budget_alert_usecase.dart';
import '../../../domain/usecases/budget/deactivate_budget_usecase.dart';
import 'budget_event.dart';
import 'budget_state.dart';

/// Bloc for managing budget state
class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  /// Create budget use case
  final CreateBudgetUseCase createBudget;

  /// Get user budgets use case
  final GetUserBudgetsUseCase getUserBudgets;

  /// Get budget progress use case
  final GetBudgetProgressUseCase getBudgetProgress;

  /// Check budget alerts use case
  final CheckBudgetAlertUseCase checkBudgetAlerts;

  /// Deactivate budget use case
  final DeactivateBudgetUseCase deactivateBudget;

  /// Constructor
  BudgetBloc({
    required this.createBudget,
    required this.getUserBudgets,
    required this.getBudgetProgress,
    required this.checkBudgetAlerts,
    required this.deactivateBudget,
  }) : super(const BudgetInitial()) {
    on<CreateBudgetEvent>(_onCreateBudget);
    on<GetUserBudgetsEvent>(_onGetUserBudgets);
    on<GetBudgetProgressEvent>(_onGetBudgetProgress);
    on<CheckBudgetAlertsEvent>(_onCheckBudgetAlerts);
    on<DeactivateBudgetEvent>(_onDeactivateBudget);
  }

  Future<void> _onCreateBudget(
    CreateBudgetEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(const BudgetLoading());

    final result = await createBudget(
      userId: event.userId,
      categoryId: event.categoryId,
      amount: event.amount,
      period: event.period,
      startDate: event.startDate,
      endDate: event.endDate,
    );

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (budget) => emit(BudgetCreated(budget)),
    );
  }

  Future<void> _onGetUserBudgets(
    GetUserBudgetsEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(const BudgetLoading());

    final result = await getUserBudgets(
      userId: event.userId,
      period: event.period,
      activeOnly: event.activeOnly,
    );

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (budgets) {
        if (budgets.isEmpty) {
          emit(const BudgetsEmpty());
        } else {
          emit(BudgetsLoaded(budgets));
        }
      },
    );
  }

  Future<void> _onGetBudgetProgress(
    GetBudgetProgressEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(const BudgetLoading());

    final result = await getBudgetProgress(budgetId: event.budgetId);

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (progress) => emit(BudgetProgressLoaded(progress)),
    );
  }

  Future<void> _onCheckBudgetAlerts(
    CheckBudgetAlertsEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(const BudgetLoading());

    final result = await checkBudgetAlerts(userId: event.userId);

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (alerts) => emit(BudgetAlertsLoaded(alerts)),
    );
  }

  Future<void> _onDeactivateBudget(
    DeactivateBudgetEvent event,
    Emitter<BudgetState> emit,
  ) async {
    emit(const BudgetLoading());

    final result = await deactivateBudget(budgetId: event.budgetId);

    result.fold(
      (failure) => emit(BudgetError(failure.message)),
      (budget) => emit(BudgetDeactivated(budget)),
    );
  }
}
