import 'package:equatable/equatable.dart';
import '../../../domain/entities/recurring_transaction_entity.dart';
import '../../../domain/entities/transaction_entity.dart';

enum RecurringStatus { initial, loading, loaded, success, error }

class RecurringState extends Equatable {
  final RecurringStatus status;
  final List<RecurringTransactionEntity> recurringTransactions;
  final List<RecurringTransactionEntity> dueTransactions;
  final String? errorMessage;
  final TransactionEntity? lastProcessedTransaction;

  const RecurringState({
    this.status = RecurringStatus.initial,
    this.recurringTransactions = const [],
    this.dueTransactions = const [],
    this.errorMessage,
    this.lastProcessedTransaction,
  });

  RecurringState copyWith({
    RecurringStatus? status,
    List<RecurringTransactionEntity>? recurringTransactions,
    List<RecurringTransactionEntity>? dueTransactions,
    String? errorMessage,
    TransactionEntity? lastProcessedTransaction,
  }) {
    return RecurringState(
      status: status ?? this.status,
      recurringTransactions:
          recurringTransactions ?? this.recurringTransactions,
      dueTransactions: dueTransactions ?? this.dueTransactions,
      errorMessage: errorMessage,
      lastProcessedTransaction: lastProcessedTransaction,
    );
  }

  @override
  List<Object?> get props => [
        status,
        recurringTransactions,
        dueTransactions,
        errorMessage,
        lastProcessedTransaction
      ];
}
