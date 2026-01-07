import 'package:equatable/equatable.dart';
import '../../../domain/entities/transaction_entity.dart';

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
  });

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
  });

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

  /// Transaction date
  final DateTime transactionDate;

  /// Description
  final String? description;

  /// Notes
  final String? notes;

  /// Category ID
  final int? categoryId;

  /// Constructor
  const CreateTransferEvent({
    required this.userId,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.transactionDate,
    this.description,
    this.notes,
    this.categoryId,
  });

  @override
  List<Object?> get props => [
        userId,
        fromAccountId,
        toAccountId,
        amount,
        transactionDate,
        description,
        notes,
        categoryId,
      ];
}

/// Event to get monthly transactions
class GetMonthlyTransactionsEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Constructor
  const GetMonthlyTransactionsEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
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

  /// Constructor
  const CalculateMonthlyExpensesEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
}

/// Event to calculate monthly income
class CalculateMonthlyIncomeEvent extends TransactionEvent {
  /// User ID
  final int userId;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Constructor
  const CalculateMonthlyIncomeEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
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

  /// Constructor
  const UpdateTransactionEvent(this.transaction);

  @override
  List<Object?> get props => [transaction];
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

  /// Constructor
  const DeleteTransactionEvent({
    required this.transactionId,
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [transactionId, userId, year, month];
}
