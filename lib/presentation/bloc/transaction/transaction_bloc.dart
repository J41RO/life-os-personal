import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/transaction/create_expense_usecase.dart';
import '../../../domain/usecases/transaction/create_income_usecase.dart';
import '../../../domain/usecases/transaction/create_transfer_usecase.dart';
import '../../../domain/usecases/transaction/get_monthly_transactions_usecase.dart';
import '../../../domain/usecases/transaction/get_transactions_by_account_usecase.dart';
import '../../../domain/usecases/transaction/get_transactions_by_category_usecase.dart';
import '../../../domain/usecases/transaction/calculate_monthly_expenses_usecase.dart';
import '../../../domain/usecases/transaction/calculate_monthly_income_usecase.dart';
import '../../../domain/usecases/transaction/get_exchange_rate_usecase.dart';
import '../../../domain/usecases/transaction/update_transaction_usecase.dart';
import '../../../domain/usecases/transaction/delete_transaction_usecase.dart';
import '../../../domain/usecases/transaction/get_transactions_by_type_usecase.dart';
import '../../../domain/usecases/transaction/search_transactions_usecase.dart';

import '../../../domain/usecases/user/get_current_user_usecase.dart';
import '../../../domain/usecases/budget/check_budget_threshold_usecase.dart';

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

  /// Get transactions by type use case
  final GetTransactionsByTypeUseCase getTransactionsByType;

  /// Get exchange rate use case
  final GetExchangeRateUseCase getExchangeRate;

  /// Search transactions use case
  final SearchTransactionsUseCase searchTransactions;

  /// Get current user use case
  final GetCurrentUserUseCase getCurrentUser;

  /// Check budget threshold use case
  final CheckBudgetThresholdUseCase checkBudgetThreshold;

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
    required this.getTransactionsByType,
    required this.getExchangeRate,
    required this.searchTransactions,
    required this.getCurrentUser,
    required this.checkBudgetThreshold,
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
    on<GetExchangeRateEvent>(_onGetExchangeRate);
    on<SearchTransactionsEvent>(_onSearchTransactions);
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
      payeeId: event.payeeId,
      isPending: event.isPending,
    );

    if (result.isLeft()) {
      final failure = result.fold((l) => l, (r) => null)!;
      emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      ));
      return;
    }

    final transaction = result.fold((l) => null, (r) => r)!;
    BudgetThresholdStatus alertStatus = BudgetThresholdStatus.none;
    String? alertCategory;

    // Check budget threshold for category
    final userResult = await getCurrentUser();
    if (userResult.isRight()) {
      final user = userResult.fold((l) => null, (r) => r)!;
      if (user.isBudgetAlertsEnabled && event.categoryId != null) {
        final thresholdResult = await checkBudgetThreshold(
          userId: event.userId,
          categoryId: event.categoryId!,
          transactionDate: event.transactionDate,
        );

        thresholdResult.fold(
          (_) {},
          (res) {
            alertStatus = res.status;
            alertCategory = res.categoryName;
          },
        );
      }
    }

    emit(state.copyWith(
      status: TransactionStatus.success,
      lastCreatedTransaction: transaction,
      budgetAlertStatus: alertStatus,
      budgetAlertCategoryName: alertCategory,
    ));

    add(GetMonthlyTransactionsEvent(
      userId: event.userId,
      year: event.transactionDate.year,
      month: event.transactionDate.month,
      targetCurrency: event.targetCurrency,
    ));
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
      payeeId: event.payeeId,
      isPending: event.isPending,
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

        add(GetMonthlyTransactionsEvent(
          userId: event.userId,
          year: event.transactionDate.year,
          month: event.transactionDate.month,
          targetCurrency: event.targetCurrency,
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
      destinationAmount: event.destinationAmount,
      transactionDate: event.transactionDate,
      description: event.description,
      // Append exchange rate info to notes if present
      notes: event.exchangeRate != null
          ? '${event.notes ?? ''}\n(Tasa: ${event.exchangeRate})'.trim()
          : event.notes,
      categoryId: event.categoryId,
      payeeId: event.payeeId,
      isPending: event.isPending,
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

        add(GetMonthlyTransactionsEvent(
          userId: event.userId,
          year: event.transactionDate.year,
          month: event.transactionDate.month,
          targetCurrency: event.targetCurrency,
        ));
      },
    );
  }

  Future<void> _onGetMonthlyTransactions(
    GetMonthlyTransactionsEvent event,
    Emitter<TransactionState> emit,
  ) async {
    if (state.status == TransactionStatus.initial) {
      emit(state.copyWith(status: TransactionStatus.loading));
    }

    final result = await getMonthlyTransactions(
      userId: event.userId,
      year: event.year,
      month: event.month,
      sortOption: event.sortOption,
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

        add(CalculateMonthlyExpensesEvent(
          userId: event.userId,
          year: event.year,
          month: event.month,
          targetCurrency: event.targetCurrency,
        ));
        add(CalculateMonthlyIncomeEvent(
          userId: event.userId,
          year: event.year,
          month: event.month,
          targetCurrency: event.targetCurrency,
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
    final result = await calculateMonthlyExpenses(
      userId: event.userId,
      year: event.year,
      month: event.month,
      targetCurrency: event.targetCurrency,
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
    final result = await calculateMonthlyIncome(
      userId: event.userId,
      year: event.year,
      month: event.month,
      targetCurrency: event.targetCurrency,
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

    final result = await getTransactionsByType(
      GetTransactionsByTypeParams(
        userId: event.userId,
        type: event.type,
      ),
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
          targetCurrency: event.targetCurrency,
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
          targetCurrency: event.targetCurrency,
        ));
      },
    );
  }

  Future<void> _onGetExchangeRate(
    GetExchangeRateEvent event,
    Emitter<TransactionState> emit,
  ) async {
    // Only emit loading for rate if needed, or handle silently?
    // Let's emit a state change so UI can show loading spinner for rate
    // But we don't want to reset the whole form status to loading which might block fields?
    // The current UI uses `state.status == TransactionStatus.loading`.
    // We should probably add a specific status or field for rate loading, OR just use the general one.
    // For simplicity, use general one but be careful.
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await getExchangeRate(from: event.from, to: event.to);

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: 'Failed to fetch rate: ${failure.message}',
      )),
      (rate) => emit(state.copyWith(
        status: TransactionStatus.success, // Or just pure state update?
        exchangeRate: rate,
      )),
    );
  }

  Future<void> _onSearchTransactions(
    SearchTransactionsEvent event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await searchTransactions(
      event.userId,
      event.query,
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
}
