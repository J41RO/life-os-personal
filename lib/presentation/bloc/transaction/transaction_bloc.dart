import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/transaction/create_expense_usecase.dart';
import '../../../domain/usecases/transaction/create_income_usecase.dart';
import '../../../domain/usecases/transaction/create_transfer_usecase.dart';
import '../../../domain/usecases/transaction/get_monthly_transactions_usecase.dart';
import '../../../domain/usecases/transaction/get_transactions_by_account_usecase.dart';
import '../../../domain/usecases/transaction/get_transactions_by_category_usecase.dart';
import '../../../domain/usecases/transaction/calculate_monthly_expenses_usecase.dart';
import '../../../domain/usecases/transaction/calculate_monthly_income_usecase.dart';
import '../../../domain/usecases/transaction/update_transaction_usecase.dart';
import '../../../domain/usecases/transaction/delete_transaction_usecase.dart';
import '../../../domain/repositories/transaction_repository.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

/// Bloc for managing transaction state
class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  /// Create expense use case
  final CreateExpenseUseCase createExpense;

  /// Create income use case
  final CreateIncomeUseCase createIncome;

  /// Create transfer use case
  final CreateTransferUseCase createTransfer;

  /// Get monthly transactions use case
  final GetMonthlyTransactionsUseCase getMonthlyTransactions;

  /// Get transactions by account use case
  final GetTransactionsByAccountUseCase getTransactionsByAccount;

  /// Get transactions by category use case
  final GetTransactionsByCategoryUseCase getTransactionsByCategory;

  /// Calculate monthly expenses use case
  final CalculateMonthlyExpensesUseCase calculateMonthlyExpenses;

  /// Calculate monthly income use case
  final CalculateMonthlyIncomeUseCase calculateMonthlyIncome;

  /// Update transaction use case
  final UpdateTransactionUseCase updateTransaction;

  /// Delete transaction use case
  final DeleteTransactionUseCase deleteTransaction;

  /// Transaction repository
  final TransactionRepository transactionRepository;

  /// Constructor
  TransactionBloc({
    required this.createExpense,
    required this.createIncome,
    required this.createTransfer,
    required this.getMonthlyTransactions,
    required this.getTransactionsByAccount,
    required this.getTransactionsByCategory,
    required this.calculateMonthlyExpenses,
    required this.calculateMonthlyIncome,
    required this.updateTransaction,
    required this.deleteTransaction,
    required this.transactionRepository,
  }) : super(const TransactionState()) {
    on<CreateExpenseEvent>(_onCreateExpense);
    on<CreateIncomeEvent>(_onCreateIncome);
    on<CreateTransferEvent>(_onCreateTransfer);
    on<GetMonthlyTransactionsEvent>(_onGetMonthlyTransactions);
    on<GetTransactionsByAccountEvent>(_onGetTransactionsByAccount);
    on<GetTransactionsByCategoryEvent>(_onGetTransactionsByCategory);
    on<CalculateMonthlyExpensesEvent>(_onCalculateMonthlyExpenses);
    on<CalculateMonthlyIncomeEvent>(_onCalculateMonthlyIncome);
    on<GetTransactionsByTypeEvent>(_onGetTransactionsByType);
    on<UpdateTransactionEvent>(_onUpdateTransaction);
    on<DeleteTransactionEvent>(_onDeleteTransaction);
  }

  Future<void> _onCreateExpense(
    CreateExpenseEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await createExpense(
      userId: event.userId,
      accountId: event.accountId,
      categoryId: event.categoryId,
      amount: event.amount,
      transactionDate: event.transactionDate,
      description: event.description,
      notes: event.notes,
      tags: event.tags,
      isRecurring: event.isRecurring,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transaction) {
        emit(state.copyWith(
          status: TransactionStatus.success,
          lastCreatedTransaction: transaction,
        ));

        // Auto-reload monthly transactions
        add(GetMonthlyTransactionsEvent(
          userId: event.userId,
          year: event.transactionDate.year,
          month: event.transactionDate.month,
        ));
      },
    );
  }

  Future<void> _onCreateIncome(
    CreateIncomeEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await createIncome(
      userId: event.userId,
      accountId: event.accountId,
      categoryId: event.categoryId,
      amount: event.amount,
      transactionDate: event.transactionDate,
      description: event.description,
      notes: event.notes,
      tags: event.tags,
      isRecurring: event.isRecurring,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transaction) {
        emit(state.copyWith(
          status: TransactionStatus.success,
          lastCreatedTransaction: transaction,
        ));

        // Auto-reload monthly transactions
        add(GetMonthlyTransactionsEvent(
          userId: event.userId,
          year: event.transactionDate.year,
          month: event.transactionDate.month,
        ));
      },
    );
  }

  Future<void> _onCreateTransfer(
    CreateTransferEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await createTransfer(
      userId: event.userId,
      fromAccountId: event.fromAccountId,
      toAccountId: event.toAccountId,
      amount: event.amount,
      transactionDate: event.transactionDate,
      description: event.description,
      notes: event.notes,
      categoryId: event.categoryId,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transaction) {
        emit(state.copyWith(
          status: TransactionStatus.success,
          lastCreatedTransaction: transaction,
        ));

        // Auto-reload monthly transactions
        add(GetMonthlyTransactionsEvent(
          userId: event.userId,
          year: event.transactionDate.year,
          month: event.transactionDate.month,
        ));
      },
    );
  }

  Future<void> _onGetMonthlyTransactions(
    GetMonthlyTransactionsEvent event,
    Emitter<TransactionState> emit,
  ) async {
    // Solo cambiar a loading si es la primera carga para evitar parpadeos
    if (state.status == TransactionStatus.initial) {
      emit(state.copyWith(status: TransactionStatus.loading));
    }

    final result = await getMonthlyTransactions(
      userId: event.userId,
      year: event.year,
      month: event.month,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transactions) {
        emit(state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
        ));

        // Calcular gastos e ingresos del mes
        add(CalculateMonthlyExpensesEvent(
          userId: event.userId,
          year: event.year,
          month: event.month,
        ));
        add(CalculateMonthlyIncomeEvent(
          userId: event.userId,
          year: event.year,
          month: event.month,
        ));
      },
    );
  }

  Future<void> _onGetTransactionsByAccount(
    GetTransactionsByAccountEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await getTransactionsByAccount(
      accountId: event.accountId,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transactions) {
        emit(state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
        ));
      },
    );
  }

  Future<void> _onGetTransactionsByCategory(
    GetTransactionsByCategoryEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await getTransactionsByCategory(
      categoryId: event.categoryId,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transactions) {
        emit(state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
        ));
      },
    );
  }

  Future<void> _onCalculateMonthlyExpenses(
    CalculateMonthlyExpensesEvent event,
    Emitter<TransactionState> emit,
  ) async {
    // No emitir loading acá para no interrumpir otras visualizaciones
    final result = await calculateMonthlyExpenses(
      userId: event.userId,
      year: event.year,
      month: event.month,
    );

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (totalExpenses) => emit(state.copyWith(
        monthlyExpenses: totalExpenses,
      )),
    );
  }

  Future<void> _onCalculateMonthlyIncome(
    CalculateMonthlyIncomeEvent event,
    Emitter<TransactionState> emit,
  ) async {
    // No emitir loading acá para no interrumpir otras visualizaciones
    final result = await calculateMonthlyIncome(
      userId: event.userId,
      year: event.year,
      month: event.month,
    );

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (totalIncome) => emit(state.copyWith(
        monthlyIncome: totalIncome,
      )),
    );
  }

  Future<void> _onGetTransactionsByType(
    GetTransactionsByTypeEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await transactionRepository.getTransactionsByType(
      event.userId,
      event.type,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transactions) {
        emit(state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
        ));
      },
    );
  }

  Future<void> _onUpdateTransaction(
    UpdateTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await updateTransaction(event.transaction);

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transaction) {
        // Emit updated state for listener
        emit(TransactionUpdated(transaction));

        // Auto-reload monthly transactions
        add(GetMonthlyTransactionsEvent(
          userId: transaction.userId,
          year: transaction.transactionDate.year,
          month: transaction.transactionDate.month,
        ));
      },
    );
  }

  Future<void> _onDeleteTransaction(
    DeleteTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await deleteTransaction(event.transactionId);

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (_) {
        // Emit deleted state for listener
        emit(const TransactionDeleted());

        // Auto-reload monthly transactions
        add(GetMonthlyTransactionsEvent(
          userId: event.userId,
          year: event.year,
          month: event.month,
        ));
      },
    );
  }
}
