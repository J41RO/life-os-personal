import 'package:equatable/equatable.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/entities/sort_option.dart';

/// Base class for Transaction events
abstract class TransactionEvent extends Equatable {
  /// Constructor
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

/// Event to create an expense
class CreateExpenseEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Account ID
  final int accountId;

  /// Category ID
  final int categoryId;

  /// Amount
  final double amount;

  /// Transaction date
  final DateTime transactionDate;

  /// Description
  final String? description;

  /// Notes
  final String? notes;

  /// Tags
  final String? tags;

  /// Recurring flag
  final bool isRecurring;

  /// Target currency for refresh
  final String targetCurrency;

  /// Payee ID
  final int? payeeId;

  /// Constructor
  const CreateExpenseEvent({
    required this.userId,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.transactionDate,
    this.description,
    this.notes,
    this.tags,
    this.isRecurring = false,
    required this.targetCurrency,
    this.payeeId,
    this.isPending = false,
  });

  /// Pending status
  final bool isPending;

  @override
  List<Object?> get props => [
        userId,
        accountId,
        categoryId,
        amount,
        transactionDate,
        description,
        notes,
        tags,
        isRecurring,
        targetCurrency,
        payeeId,
        isPending,
      ];
}

/// Event to create an income
class CreateIncomeEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Account ID
  final int accountId;

  /// Category ID
  final int categoryId;

  /// Amount
  final double amount;

  /// Transaction date
  final DateTime transactionDate;

  /// Description
  final String? description;

  /// Notes
  final String? notes;

  /// Tags
  final String? tags;

  /// Recurring flag
  final bool isRecurring;

  /// Target currency for refresh
  final String targetCurrency;

  /// Payee ID
  final int? payeeId;

  /// Constructor
  const CreateIncomeEvent({
    required this.userId,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.transactionDate,
    this.description,
    this.notes,
    this.tags,
    this.isRecurring = false,
    required this.targetCurrency,
    this.payeeId,
    this.isPending = false,
  });

  /// Pending status
  final bool isPending;

  @override
  List<Object?> get props => [
        userId,
        accountId,
        categoryId,
        amount,
        transactionDate,
        description,
        notes,
        tags,
        isRecurring,
        targetCurrency,
        payeeId,
        isPending,
      ];
}

/// Event to create a transfer
class CreateTransferEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// From Account ID
  final int fromAccountId;

  /// To Account ID
  final int toAccountId;

  /// Amount
  final double amount;

  /// Destination Amount (for multi-currency transfers)
  final double? destinationAmount;

  /// Exchange Rate (for tracking multi-currency transfers)
  final double? exchangeRate;

  /// Transaction date
  final DateTime transactionDate;

  /// Description
  final String? description;

  /// Notes
  final String? notes;

  /// Category ID
  final int? categoryId;

  /// Target currency for refresh
  final String targetCurrency;

  /// Payee ID
  final int? payeeId;

  /// Pending flag
  final bool isPending;

  /// Constructor
  const CreateTransferEvent({
    required this.userId,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    this.destinationAmount,
    this.exchangeRate,
    required this.transactionDate,
    this.description,
    this.notes,
    this.categoryId,
    required this.targetCurrency,
    this.payeeId,
    this.isPending = false,
  });

  @override
  List<Object?> get props => [
        userId,
        fromAccountId,
        toAccountId,
        amount,
        destinationAmount,
        exchangeRate,
        transactionDate,
        description,
        notes,
        categoryId,
        targetCurrency,
        payeeId,
        isPending,
      ];
}

/// Event to get monthly transactions
class GetMonthlyTransactionsEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Year
  final int year;

  /// Month
  /// Month
  final int month;

  /// Target currency
  final String targetCurrency;

  /// Sort Option
  final SortOption sortOption;

  /// Constructor
  const GetMonthlyTransactionsEvent({
    required this.userId,
    required this.year,
    required this.month,
    required this.targetCurrency,
    this.sortOption = SortOption.dateDesc,
  });

  @override
  List<Object?> get props => [userId, year, month, targetCurrency, sortOption];
}

/// Event to get transactions by account
class GetTransactionsByAccountEvent extends TransactionEvent {
  /// Account ID
  final int accountId;

  /// Constructor
  const GetTransactionsByAccountEvent(this.accountId);

  @override
  List<Object?> get props => [accountId];
}

/// Event to get transactions by category
class GetTransactionsByCategoryEvent extends TransactionEvent {
  /// Category ID
  final int categoryId;

  /// Constructor
  const GetTransactionsByCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

/// Event to calculate monthly expenses
class CalculateMonthlyExpensesEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Target currency
  final String targetCurrency;

  /// Constructor
  const CalculateMonthlyExpensesEvent({
    required this.userId,
    required this.year,
    required this.month,
    required this.targetCurrency,
  });

  @override
  List<Object?> get props => [userId, year, month, targetCurrency];
}

/// Event to calculate monthly income
class CalculateMonthlyIncomeEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Target currency
  final String targetCurrency;

  /// Constructor
  const CalculateMonthlyIncomeEvent({
    required this.userId,
    required this.year,
    required this.month,
    required this.targetCurrency,
  });

  @override
  List<Object?> get props => [userId, year, month, targetCurrency];
}

/// Event to get transactions by type
class GetTransactionsByTypeEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Transaction Type
  final String type;

  /// Constructor
  const GetTransactionsByTypeEvent({
    required this.userId,
    required this.type,
  });

  @override
  List<Object?> get props => [userId, type];
}

/// Event to update a transaction
class UpdateTransactionEvent extends TransactionEvent {
  /// The transaction to update
  final TransactionEntity transaction;

  /// Target currency for refresh
  final String targetCurrency;

  /// Constructor
  const UpdateTransactionEvent(this.transaction,
      {required this.targetCurrency});

  @override
  List<Object?> get props => [transaction, targetCurrency];
}

/// Event to delete a transaction
class DeleteTransactionEvent extends TransactionEvent {
  /// Transaction ID
  final int transactionId;

  /// User ID for reload
  final int userId;

  /// Year for reload
  final int year;

  /// Month for reload
  final int month;

  /// Target currency for refresh
  final String targetCurrency;

  /// Constructor
  const DeleteTransactionEvent({
    required this.transactionId,
    required this.userId,
    required this.year,
    required this.month,
    required this.targetCurrency,
  });

  @override
  List<Object?> get props => [transactionId, userId, year, month];
}

/// Event to get exchange rate
class GetExchangeRateEvent extends TransactionEvent {
  /// From Currency
  final String from;

  /// To Currency
  final String to;

  /// Constructor
  const GetExchangeRateEvent({
    required this.from,
    required this.to,
  });

  @override
  List<Object?> get props => [from, to];
}

/// Event significantly to search transactions
class SearchTransactionsEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Query
  final String query;

  /// Constructor
  const SearchTransactionsEvent({required this.userId, required this.query});

  @override
  List<Object?> get props => [userId, query];
}
