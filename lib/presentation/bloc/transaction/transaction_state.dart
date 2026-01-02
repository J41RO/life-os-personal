import 'package:equatable/equatable.dart';
import '../../../domain/entities/transaction_entity.dart';

/// Base class for Transaction state
abstract class TransactionState extends Equatable {
  /// Constructor
  const TransactionState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class TransactionInitial extends TransactionState {
  /// Constructor
  const TransactionInitial();
}

/// Loading state
class TransactionLoading extends TransactionState {
  /// Constructor
  const TransactionLoading();
}

/// State when transaction is created
class TransactionCreated extends TransactionState {
  /// Created transaction
  final TransactionEntity transaction;

  /// Transaction type
  final String type; // expense, income, transfer

  /// Constructor
  const TransactionCreated({
    required this.transaction,
    required this.type,
  });

  @override
  List<Object?> get props => [transaction, type];
}

/// State when transactions are loaded
class TransactionsLoaded extends TransactionState {
  /// List of transactions
  final List<TransactionEntity> transactions;

  /// Constructor
  const TransactionsLoaded(this.transactions);

  @override
  List<Object?> get props => [transactions];
}

/// State when monthly transactions are loaded
class MonthlyTransactionsLoaded extends TransactionState {
  /// List of transactions
  final List<TransactionEntity> transactions;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Constructor
  const MonthlyTransactionsLoaded({
    required this.transactions,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [transactions, year, month];
}

/// State when monthly expenses are calculated
class MonthlyExpensesCalculated extends TransactionState {
  /// Total expenses
  final double totalExpenses;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Constructor
  const MonthlyExpensesCalculated({
    required this.totalExpenses,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [totalExpenses, year, month];
}

/// State when monthly income is calculated
class MonthlyIncomeCalculated extends TransactionState {
  /// Total income
  final double totalIncome;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Constructor
  const MonthlyIncomeCalculated({
    required this.totalIncome,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [totalIncome, year, month];
}

/// State when transaction is deleted
class TransactionDeleted extends TransactionState {
  /// Deleted transaction ID
  final int transactionId;

  /// Constructor
  const TransactionDeleted(this.transactionId);

  @override
  List<Object?> get props => [transactionId];
}

/// Error state
class TransactionError extends TransactionState {
  /// Error message
  final String message;

  /// Constructor
  const TransactionError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when no transactions found
class TransactionsEmpty extends TransactionState {
  /// Constructor
  const TransactionsEmpty();
}
