import 'package:equatable/equatable.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/usecases/budget/check_budget_threshold_usecase.dart';

/// Status of the transaction operation.
enum TransactionStatus {
  /// Initial state, no action taken yet.
  initial,

  /// Operation is in progress.
  loading,

  /// Operation completed successfully.
  success,

  /// Operation failed.
  failure
}

/// Represents the state of the transaction management system.
class TransactionState extends Equatable {
  /// The current status of the transaction operation.
  final TransactionStatus status;

  /// The list of transactions, typically for the current month or filtered view.
  final List<TransactionEntity> transactions;

  /// The total expenses calculated for the current period.
  final double monthlyExpenses;

  /// The total income calculated for the current period.
  final double monthlyIncome;

  /// Error message in case of failure.
  final String errorMessage;

  /// The most recently created transaction, used for triggering one-time UI events like SnackBars.
  final TransactionEntity? lastCreatedTransaction;

  /// Latest exchange rate fetched (optional)
  final double? exchangeRate;

  /// Budget alert status (for notification)
  final BudgetThresholdStatus budgetAlertStatus;

  /// Category name for the alert (optional)
  final String? budgetAlertCategoryName;

  /// Creates a [TransactionState].
  const TransactionState({
    this.status = TransactionStatus.initial,
    this.transactions = const [],
    this.monthlyExpenses = 0.0,
    this.monthlyIncome = 0.0,
    this.errorMessage = '',
    this.lastCreatedTransaction,
    this.exchangeRate,
    this.budgetAlertStatus = BudgetThresholdStatus.none,
    this.budgetAlertCategoryName,
  });

  /// Creates a copy of the current state with optional property updates.
  TransactionState copyWith({
    TransactionStatus? status,
    List<TransactionEntity>? transactions,
    double? monthlyExpenses,
    double? monthlyIncome,
    String? errorMessage,
    TransactionEntity? lastCreatedTransaction,
    double? exchangeRate,
    BudgetThresholdStatus? budgetAlertStatus,
    String? budgetAlertCategoryName,
  }) {
    return TransactionState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      errorMessage: errorMessage ?? this.errorMessage,
      lastCreatedTransaction: lastCreatedTransaction,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      budgetAlertStatus: budgetAlertStatus ?? this.budgetAlertStatus,
      budgetAlertCategoryName:
          budgetAlertCategoryName ?? this.budgetAlertCategoryName,
    );
  }

  @override

  /// List of properties used for equality comparison.
  List<Object?> get props => [
        status,
        transactions,
        monthlyExpenses,
        monthlyIncome,
        errorMessage,
        lastCreatedTransaction,
        exchangeRate,
        budgetAlertStatus,
        budgetAlertCategoryName,
      ];
}

/// State emitted when a transaction is successfully updated
class TransactionUpdated extends TransactionState {
  /// The updated transaction
  final TransactionEntity transaction;

  /// Constructor
  const TransactionUpdated(this.transaction)
      : super(status: TransactionStatus.success);

  @override
  List<Object?> get props => [
        transaction,
        status,
        transactions,
        monthlyExpenses,
        monthlyIncome,
        errorMessage
      ];
}

/// State emitted when a transaction is successfully deleted
class TransactionDeleted extends TransactionState {
  /// Constructor
  const TransactionDeleted() : super(status: TransactionStatus.success);

  @override
  List<Object?> get props =>
      [status, transactions, monthlyExpenses, monthlyIncome, errorMessage];
}
