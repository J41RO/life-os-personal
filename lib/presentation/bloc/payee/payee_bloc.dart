import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/payee_entity.dart';
import '../../../domain/usecases/payee/get_payees_usecase.dart';
import '../../../domain/usecases/payee/create_payee_usecase.dart';
import '../../../domain/usecases/payee/update_payee_usecase.dart';
import '../../../domain/usecases/payee/delete_payee_usecase.dart';

part 'payee_event.dart';
part 'payee_state.dart';

class PayeeBloc extends Bloc<PayeeEvent, PayeeState> {
  final GetPayeesUseCase getPayees;
  final CreatePayeeUseCase createPayee;
  final UpdatePayeeUseCase updatePayee;
  final DeletePayeeUseCase deletePayee;

  PayeeBloc({
    required this.getPayees,
    required this.createPayee,
    required this.updatePayee,
    required this.deletePayee,
  }) : super(const PayeeState()) {
    on<LoadPayees>(_onLoadPayees);
    on<CreatePayee>(_onCreatePayee);
    on<UpdatePayee>(_onUpdatePayee);
    on<DeletePayee>(_onDeletePayee);
  }

  Future<void> _onLoadPayees(
    LoadPayees event,
    Emitter<PayeeState> emit,
  ) async {
    emit(state.copyWith(status: PayeeStatus.loading));
    final result = await getPayees(event.userId);
    result.fold(
      (failure) => emit(state.copyWith(
        status: PayeeStatus.failure,
        errorMessage: failure.message,
      )),
      (payees) => emit(state.copyWith(
        status: PayeeStatus.success,
        payees: payees,
      )),
    );
  }

  Future<void> _onCreatePayee(
    CreatePayee event,
    Emitter<PayeeState> emit,
  ) async {
    // We keep list as is or show loading? Maybe better to keep list and show local loading if needed.
    // Ideally we want to add to the list optimistically or re-fetch.
    // For now, let's re-fetch or append. Append is better UX.
    final result = await createPayee(event.payee);
    result.fold(
      (failure) => emit(state.copyWith(
        status: PayeeStatus.failure,
        errorMessage: failure.message,
      )),
      (newPayee) {
        final currentPayees = List<PayeeEntity>.from(state.payees);
        currentPayees.add(newPayee);
        emit(state.copyWith(
          status: PayeeStatus.success,
          payees: currentPayees,
        ));
      },
    );
  }

  Future<void> _onUpdatePayee(
    UpdatePayee event,
    Emitter<PayeeState> emit,
  ) async {
    final result = await updatePayee(event.payee);
    result.fold(
      (failure) => emit(state.copyWith(
        status: PayeeStatus.failure,
        errorMessage: failure.message,
      )),
      (updatedPayee) {
        final currentPayees = List<PayeeEntity>.from(state.payees);
        final index = currentPayees.indexWhere((p) => p.id == updatedPayee.id);
        if (index != -1) {
          currentPayees[index] = updatedPayee;
          emit(state.copyWith(
            status: PayeeStatus.success,
            payees: currentPayees,
          ));
        }
      },
    );
  }

  Future<void> _onDeletePayee(
    DeletePayee event,
    Emitter<PayeeState> emit,
  ) async {
    final result = await deletePayee(event.payeeId);
    result.fold(
      (failure) => emit(state.copyWith(
        status: PayeeStatus.failure,
        errorMessage: failure.message,
      )),
      (_) {
        final currentPayees = List<PayeeEntity>.from(state.payees);
        currentPayees.removeWhere((p) => p.id == event.payeeId);
        emit(state.copyWith(
          status: PayeeStatus.success,
          payees: currentPayees,
        ));
      },
    );
  }
}
