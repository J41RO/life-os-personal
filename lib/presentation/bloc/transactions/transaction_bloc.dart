import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/entities/financial_entities.dart';
import '../../../../domain/usecases/create_transaction_use_case.dart';
import '../../../../domain/usecases/update_account_balance_use_case.dart';
import '../../../../domain/repositories/i_transaction_repository.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final CreateTransactionUseCase createTransaction;
  final UpdateAccountBalanceUseCase updateAccountBalance;
  final ITransactionRepository repository;

  TransactionBloc({
    required this.createTransaction,
    required this.updateAccountBalance,
    required this.repository,
  }) : super(TransactionInitial()) {
    on<CreateTransaction>(_onCreateTransaction);
    on<LoadTransactions>(_onLoadTransactions);
    on<DeleteTransaction>(_onDeleteTransaction);
  }

  Future<void> _onCreateTransaction(
    CreateTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());

    // 1. Crear la transacción
    final result = await createTransaction(event.transaction);

    await result.fold(
      (failure) async =>
          emit(const TransactionError('Error al crear la transacción')),
      (_) async {
        // 2. Calcular y actualizar saldo de cuenta origen
        double sourceBalance = event.currentAccountBalance;
        if (event.transaction.type == TransactionType.income) {
          sourceBalance += event.transaction.amount;
        } else {
          // Gasto o Transferencia (ambos restan de la cuenta origen)
          sourceBalance -= event.transaction.amount;
        }

        final sourceUpdateResult = await updateAccountBalance(
          UpdateAccountBalanceParams(
            accountId: event.transaction.accountId,
            newBalance: sourceBalance,
          ),
        );

        // Si falla la cuenta origen, abortamos
        if (sourceUpdateResult.isLeft()) {
          emit(const TransactionError('Error al actualizar cuenta origen'));
          return;
        }

        // 3. Manejar cuenta destino si es transferencia
        if (event.transaction.type == TransactionType.transfer &&
            event.transaction.toAccountId != null &&
            event.destinationAccountBalance != null) {
          final targetBalance =
              event.destinationAccountBalance! + event.transaction.amount;
          final targetUpdateResult = await updateAccountBalance(
            UpdateAccountBalanceParams(
              accountId: event.transaction.toAccountId!,
              newBalance: targetBalance,
            ),
          );

          if (targetUpdateResult.isLeft()) {
            emit(const TransactionError('Error al actualizar cuenta destino'));
            return;
          }
        }

        emit(TransactionOperationSuccess());
      },
    );
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());

    final result = await repository.getTransactions(
      startDate: event.startDate,
      endDate: event.endDate,
      accountId: event.accountId,
      categoryId: event.categoryId,
    );

    result.fold(
      (failure) =>
          emit(const TransactionError('Error al cargar transacciones')),
      (transactions) => emit(TransactionLoaded(transactions)),
    );
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());

    final result = await repository.deleteTransaction(event.transaction.id);

    if (result.isLeft()) {
      emit(const TransactionError('Error al eliminar la transacción'));
      return;
    }

    // Reversar saldo cuenta origen
    double sourceBalance = event.currentAccountBalance;
    if (event.transaction.type == TransactionType.income) {
      sourceBalance -= event.transaction.amount;
    } else {
      sourceBalance += event.transaction.amount;
    }

    final sourceUpdateResult = await updateAccountBalance(
      UpdateAccountBalanceParams(
        accountId: event.transaction.accountId,
        newBalance: sourceBalance,
      ),
    );

    if (sourceUpdateResult.isLeft()) {
      emit(const TransactionError('Error al actualizar cuenta origen'));
      return;
    }

    // Reversar saldo cuenta destino si es transferencia
    if (event.transaction.type == TransactionType.transfer &&
        event.transaction.toAccountId != null &&
        event.destinationAccountBalance != null) {
      final targetBalance =
          event.destinationAccountBalance! - event.transaction.amount;
      final targetUpdateResult = await updateAccountBalance(
        UpdateAccountBalanceParams(
          accountId: event.transaction.toAccountId!,
          newBalance: targetBalance,
        ),
      );

      if (targetUpdateResult.isLeft()) {
        emit(const TransactionError('Error al actualizar cuenta destino'));
        return;
      }
    }

    emit(TransactionOperationSuccess());
  }
}
