import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_os_finance/domain/usecases/create_debt_use_case.dart';
import 'package:life_os_finance/domain/usecases/get_debts_use_case.dart';
import 'package:life_os_finance/domain/usecases/delete_debt_use_case.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/presentation/bloc/debt/debt_state.dart';

/// Cubit para gestionar la lógica de presentación de deudas.
/// Orquesta la carga de deudas y operaciones de creación/eliminación.
class DebtCubit extends Cubit<DebtState> {
  final GetDebtsUseCase getDebts;
  final CreateDebtUseCase createDebt;
  final DeleteDebtUseCase deleteDebt;

  DebtCubit({
    required this.getDebts,
    required this.createDebt,
    required this.deleteDebt,
  }) : super(DebtInitial());

  /// Carga la lista de deudas desde el repositorio.
  Future<void> loadDebts() async {
    emit(DebtLoading());
    final result = await getDebts();
    result.fold(
      (failure) => emit(const DebtError('Error al cargar deudas')),
      (debts) => emit(DebtLoaded(debts)),
    );
  }

  /// Registra una nueva deuda y refresca la lista.
  Future<void> addDebt(Liability debt) async {
    emit(DebtLoading());
    final result = await createDebt(debt);
    result.fold((failure) => emit(const DebtError('Error al crear la deuda')), (
      _,
    ) {
      emit(DebtOperationSuccess());
      loadDebts();
    });
  }

  /// Elimina una deuda y refresca la lista.
  Future<void> removeDebt(String id) async {
    emit(DebtLoading());
    final result = await deleteDebt(id);
    result.fold(
      (failure) => emit(const DebtError('Error al eliminar la deuda')),
      (_) {
        emit(DebtOperationSuccess());
        loadDebts();
      },
    );
  }
}
