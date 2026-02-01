import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../../domain/repositories/i_budget_repository.dart';
import '../../../domain/usecases/set_budget_use_case.dart';
import '../../../domain/usecases/get_budgets_use_case.dart';
import '../../../domain/usecases/delete_budget_use_case.dart';
import '../../../domain/usecases/get_budget_progress_use_case.dart';
import '../../../domain/usecases/generate_budget_notifications_use_case.dart';
import '../../../domain/usecases/calculate_retroactive_history_use_case.dart';
import 'budget_event.dart';
import 'budget_state.dart';

class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  final SetBudgetUseCase setBudget;
  final GetBudgetsUseCase getBudgets;
  final DeleteBudgetUseCase deleteBudget;
  final GetBudgetProgressUseCase getBudgetProgress;
  final GenerateBudgetNotificationsUseCase? generateNotifications;
  final CalculateRetroactiveHistoryUseCase calculateRetroactiveHistory;
  final IBudgetRepository budgetRepository;

  BudgetBloc({
    required this.setBudget,
    required this.getBudgets,
    required this.deleteBudget,
    required this.getBudgetProgress,
    required this.calculateRetroactiveHistory,
    required this.budgetRepository,
    this.generateNotifications,
  }) : super(BudgetInitial()) {
    on<LoadBudgets>(_onLoadBudgets);
    on<CreateBudget>(_onCreateBudget);
    on<DeleteBudget>(_onDeleteBudget);
  }

  Future<void> _onLoadBudgets(
    LoadBudgets event,
    Emitter<BudgetState> emit,
  ) async {
    emit(BudgetLoading());
    final result = await getBudgets(event.userId);

    await result.fold(
      (failure) async =>
          emit(const BudgetError('Error al cargar presupuestos')),
      (budgets) async {
        final List<BudgetProgress> progressList = [];
        for (final budget in budgets) {
          // 1. Generar historial retroactivo (si no existe)
          await calculateRetroactiveHistory(budget);

          // 2. Cerrar períodos vencidos y asegurar que existe el período actual
          // Esto garantiza que el historial se mantenga actualizado
          await budgetRepository.closeExpiredPeriodsAndEnsureCurrent(budget);

          final progressResult = await getBudgetProgress(budget);
          progressResult.fold((failure) {
            // Si falla el progreso, al menos mostramos el presupuesto con valores por defecto
            final now = DateTime.now();
            final totalDays = budget.period == BudgetPeriod.weekly
                ? 7
                : DateTime(now.year, now.month + 1, 0).day;
            progressList.add(
              BudgetProgress(
                budget: budget,
                actualExpense: 0.0,
                percentage: 0.0,
                projectedExpense: 0.0,
                projectedOverspend: 0.0,
                daysElapsed: 1,
                totalDays: totalDays,
                daysRemaining: totalDays - 1,
                healthStatus: BudgetHealthStatus.excellent,
                hasReliableProjection: false,
              ),
            );
          }, (progress) => progressList.add(progress));
        }
        emit(BudgetsLoaded(progressList));

        // Generar notificaciones automáticamente si hay presupuestos en riesgo
        if (generateNotifications != null && progressList.isNotEmpty) {
          await generateNotifications!(event.userId, progressList);
        }
      },
    );
  }

  Future<void> _onCreateBudget(
    CreateBudget event,
    Emitter<BudgetState> emit,
  ) async {
    emit(BudgetLoading());
    final result = await setBudget(event.budget);

    result.fold(
      (failure) => emit(const BudgetError('Error al guardar presupuesto')),
      (_) => emit(BudgetOperationSuccess()),
    );
  }

  Future<void> _onDeleteBudget(
    DeleteBudget event,
    Emitter<BudgetState> emit,
  ) async {
    emit(BudgetLoading());
    final result = await deleteBudget(event.budgetId);

    result.fold(
      (failure) => emit(const BudgetError('Error al eliminar presupuesto')),
      (_) {
        emit(BudgetOperationSuccess());
        add(LoadBudgets(event.userId));
      },
    );
  }
}
