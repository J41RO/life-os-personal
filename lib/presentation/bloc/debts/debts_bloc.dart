import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/repositories/debt_repository.dart';
import 'debts_event.dart';
import 'debts_state.dart';

class DebtsBloc extends Bloc<DebtsEvent, DebtsState> {
  final DebtRepository repository;
  final SharedPreferences sharedPreferences;
  static const String _seenDebtNotificationsKey = 'debt_alerts_seen_keys';

  DebtsBloc({
    required this.repository,
    required this.sharedPreferences,
  }) : super(DebtsInitial()) {
    on<LoadDebtsEvent>(_onLoadDebts);
    on<CreateDebtEvent>(_onCreateDebt);
    on<UpdateDebtEvent>(_onUpdateDebt);
    on<DeleteDebtEvent>(_onDeleteDebt);
    on<MarkDebtNotificationAsSeenEvent>(_onMarkNotificationAsSeen);
  }

  Future<void> _onLoadDebts(
    LoadDebtsEvent event,
    Emitter<DebtsState> emit,
  ) async {
    emit(DebtsLoading());
    final result = await repository.getDebts(event.userId);
    result.fold(
      (failure) => emit(DebtsError(failure.message)),
      (debts) {
        final liabilities = debts.where((d) => d.type == 'borrow').toList();
        final assets = debts.where((d) => d.type == 'lend').toList();

        final seenKeys =
            sharedPreferences.getStringList(_seenDebtNotificationsKey) ?? [];

        emit(DebtsLoaded(
          liabilities: liabilities,
          assets: assets,
          seenNotificationKeys: seenKeys,
        ));
      },
    );
  }

  Future<void> _onMarkNotificationAsSeen(
    MarkDebtNotificationAsSeenEvent event,
    Emitter<DebtsState> emit,
  ) async {
    if (state is DebtsLoaded) {
      final loadedState = state as DebtsLoaded;

      // We use debtId as the key for simplicity, assuming IDs are permanent.
      // Unlike budgets which have month/year scope, debts are single entities.
      final key = event.debtId.toString();

      final currentSeen =
          sharedPreferences.getStringList(_seenDebtNotificationsKey) ?? [];

      if (!currentSeen.contains(key)) {
        final newSeen = List<String>.from(currentSeen)..add(key);
        await sharedPreferences.setStringList(
            _seenDebtNotificationsKey, newSeen);

        emit(DebtsLoaded(
          liabilities: loadedState.liabilities,
          assets: loadedState.assets,
          seenNotificationKeys: newSeen,
        ));
      }
    }
  }

  Future<void> _onCreateDebt(
    CreateDebtEvent event,
    Emitter<DebtsState> emit,
  ) async {
    emit(DebtsLoading());
    final result = await repository.createDebt(event.debt);
    result.fold(
      (failure) => emit(DebtsError(failure.message)),
      (debt) {
        emit(const DebtOperationSuccess('Deuda creada con éxito'));
        add(LoadDebtsEvent(event.debt.userId)); // Reload to update list
      },
    );
  }

  Future<void> _onUpdateDebt(
    UpdateDebtEvent event,
    Emitter<DebtsState> emit,
  ) async {
    emit(DebtsLoading());
    final result = await repository.updateDebt(event.debt);
    result.fold(
      (failure) => emit(DebtsError(failure.message)),
      (debt) {
        emit(const DebtOperationSuccess('Deuda actualizada con éxito'));
        add(LoadDebtsEvent(event.debt.userId)); // Reload
      },
    );
  }

  Future<void> _onDeleteDebt(
    DeleteDebtEvent event,
    Emitter<DebtsState> emit,
  ) async {
    // Note: We need userId to reload. Usually passed or stored in Bloc.
    // Simplifying by emitting success and letting UI reload or keeping previous state.
    // Better pattern: The Event should carry enough info or Bloc should hold userId.
    // Assuming UI handles reload after success message for now, or we change event to include userId.
    // Actually, DeleteDebtEvent only has ID. Let's make it emit success, and UI (Screen) will trigger reload.

    emit(DebtsLoading());
    final result = await repository.deleteDebt(event.id);
    result.fold(
      (failure) => emit(DebtsError(failure.message)),
      (_) => emit(const DebtOperationSuccess('Deuda eliminada')),
    );
  }
}
