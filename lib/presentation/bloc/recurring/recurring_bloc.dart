import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/recurring/get_recurring_transactions_usecase.dart';
import '../../../domain/usecases/recurring/create_recurring_transaction_usecase.dart';
import '../../../domain/usecases/recurring/update_recurring_transaction_usecase.dart';
import '../../../domain/usecases/recurring/delete_recurring_transaction_usecase.dart';
import '../../../domain/usecases/recurring/check_due_recurring_transactions_usecase.dart';
import '../../../domain/usecases/recurring/process_recurring_transaction_usecase.dart';
import '../../../domain/usecases/recurring/skip_recurring_transaction_usecase.dart';
import 'recurring_event.dart';
import 'recurring_state.dart';

class RecurringBloc extends Bloc<RecurringEvent, RecurringState> {
  final GetRecurringTransactionsUseCase getRecurringTransactions;
  final CreateRecurringTransactionUseCase createRecurringTransaction;
  final UpdateRecurringTransactionUseCase updateRecurringTransaction;
  final DeleteRecurringTransactionUseCase deleteRecurringTransaction;
  final CheckDueRecurringTransactionsUseCase checkDueRecurringTransactions;
  final ProcessRecurringTransactionUseCase processRecurringTransaction;
  final SkipRecurringTransactionUseCase skipRecurringTransaction;

  RecurringBloc({
    required this.getRecurringTransactions,
    required this.createRecurringTransaction,
    required this.updateRecurringTransaction,
    required this.deleteRecurringTransaction,
    required this.checkDueRecurringTransactions,
    required this.processRecurringTransaction,
    required this.skipRecurringTransaction,
  }) : super(const RecurringState()) {
    on<LoadRecurringTransactionsEvent>(_onLoadRecurringTransactions);
    on<CreateRecurringEvent>(_onCreateRecurring);
    on<UpdateRecurringEvent>(_onUpdateRecurring);
    on<DeleteRecurringEvent>(_onDeleteRecurring);
    on<CheckDueRecurringEvent>(_onCheckDueRecurring);
    on<ProcessRecurringPaymentEvent>(_onProcessRecurringPayment);
    on<SkipRecurringPaymentEvent>(_onSkipRecurringPayment);
  }

  Future<void> _onLoadRecurringTransactions(
      LoadRecurringTransactionsEvent event,
      Emitter<RecurringState> emit) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    final result = await getRecurringTransactions(event.userId);
    result.fold(
      (failure) => emit(state.copyWith(
          status: RecurringStatus.error, errorMessage: failure.message)),
      (list) => emit(state.copyWith(
          status: RecurringStatus.loaded, recurringTransactions: list)),
    );
  }

  Future<void> _onCreateRecurring(
      CreateRecurringEvent event, Emitter<RecurringState> emit) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    final result = await createRecurringTransaction(event.transaction);
    result.fold(
      (failure) => emit(state.copyWith(
          status: RecurringStatus.error, errorMessage: failure.message)),
      (transaction) {
        add(LoadRecurringTransactionsEvent(event.transaction.userId));
        emit(state.copyWith(status: RecurringStatus.success));
      },
    );
  }

  Future<void> _onUpdateRecurring(
      UpdateRecurringEvent event, Emitter<RecurringState> emit) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    final result = await updateRecurringTransaction(event.transaction);
    result.fold(
      (failure) => emit(state.copyWith(
          status: RecurringStatus.error, errorMessage: failure.message)),
      (transaction) {
        add(LoadRecurringTransactionsEvent(event.transaction.userId));
        emit(state.copyWith(status: RecurringStatus.success));
      },
    );
  }

  Future<void> _onDeleteRecurring(
      DeleteRecurringEvent event, Emitter<RecurringState> emit) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    final result = await deleteRecurringTransaction(event.id);
    result.fold(
      (failure) => emit(state.copyWith(
          status: RecurringStatus.error, errorMessage: failure.message)),
      (_) {
        add(LoadRecurringTransactionsEvent(event.userId));
        emit(state.copyWith(status: RecurringStatus.success));
      },
    );
  }

  Future<void> _onCheckDueRecurring(
      CheckDueRecurringEvent event, Emitter<RecurringState> emit) async {
    // Don't set full loading status to avoid screen flicker if just checking in background
    final result = await checkDueRecurringTransactions(event.userId);
    result.fold(
      (failure) => null, // Fail silently or log
      (list) => emit(state.copyWith(dueTransactions: list)),
    );
  }

  Future<void> _onProcessRecurringPayment(
      ProcessRecurringPaymentEvent event, Emitter<RecurringState> emit) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    final result =
        await processRecurringTransaction(event.recurringTransaction);
    result.fold(
      (failure) => emit(state.copyWith(
          status: RecurringStatus.error, errorMessage: failure.message)),
      (transaction) {
        // Reload both lists
        add(LoadRecurringTransactionsEvent(event.recurringTransaction.userId));
        add(CheckDueRecurringEvent(event.recurringTransaction.userId));
        emit(state.copyWith(
            status: RecurringStatus.success,
            lastProcessedTransaction: transaction));
      },
    );
  }

  Future<void> _onSkipRecurringPayment(
      SkipRecurringPaymentEvent event, Emitter<RecurringState> emit) async {
    emit(state.copyWith(status: RecurringStatus.loading));
    final result = await skipRecurringTransaction(event.recurringTransaction);
    result.fold(
      (failure) => emit(state.copyWith(
          status: RecurringStatus.error, errorMessage: failure.message)),
      (transaction) {
        // Reload both lists
        add(LoadRecurringTransactionsEvent(event.recurringTransaction.userId));
        add(CheckDueRecurringEvent(event.recurringTransaction.userId));
        emit(state.copyWith(status: RecurringStatus.success));
      },
    );
  }
}
