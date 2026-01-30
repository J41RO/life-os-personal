import 'package:equatable/equatable.dart';
import '../../../../domain/entities/financial_entities.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class CreateTransaction extends TransactionEvent {
  final Transaction transaction;
  final double currentAccountBalance;
  final double? destinationAccountBalance; // Para transferencias

  const CreateTransaction({
    required this.transaction,
    required this.currentAccountBalance,
    this.destinationAccountBalance,
  });

  @override
  List<Object?> get props => [
    transaction,
    currentAccountBalance,
    destinationAccountBalance,
  ];
}

class LoadTransactions extends TransactionEvent {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? accountId;
  final String? categoryId;

  const LoadTransactions({
    this.startDate,
    this.endDate,
    this.accountId,
    this.categoryId,
  });

  @override
  List<Object?> get props => [startDate, endDate, accountId, categoryId];
}

class DeleteTransaction extends TransactionEvent {
  final Transaction transaction;
  final double currentAccountBalance;
  final double? destinationAccountBalance;

  const DeleteTransaction({
    required this.transaction,
    required this.currentAccountBalance,
    this.destinationAccountBalance,
  });

  @override
  List<Object?> get props => [
    transaction,
    currentAccountBalance,
    destinationAccountBalance,
  ];
}
