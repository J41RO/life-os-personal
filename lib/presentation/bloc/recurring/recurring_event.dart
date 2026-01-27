import 'package:equatable/equatable.dart';
import '../../../domain/entities/recurring_transaction_entity.dart';

abstract class RecurringEvent extends Equatable {
  const RecurringEvent();

  @override
  List<Object?> get props => [];
}

class LoadRecurringTransactionsEvent extends RecurringEvent {
  final int userId;

  const LoadRecurringTransactionsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreateRecurringEvent extends RecurringEvent {
  final RecurringTransactionEntity transaction;

  const CreateRecurringEvent(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class UpdateRecurringEvent extends RecurringEvent {
  final RecurringTransactionEntity transaction;

  const UpdateRecurringEvent(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class DeleteRecurringEvent extends RecurringEvent {
  final int id;
  final int userId;

  const DeleteRecurringEvent(this.id, this.userId);

  @override
  List<Object?> get props => [id, userId];
}

class CheckDueRecurringEvent extends RecurringEvent {
  final int userId;

  const CheckDueRecurringEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ProcessRecurringPaymentEvent extends RecurringEvent {
  final RecurringTransactionEntity recurringTransaction;

  const ProcessRecurringPaymentEvent(this.recurringTransaction);

  @override
  List<Object?> get props => [recurringTransaction];
}

class SkipRecurringPaymentEvent extends RecurringEvent {
  final RecurringTransactionEntity recurringTransaction;

  const SkipRecurringPaymentEvent(this.recurringTransaction);

  @override
  List<Object?> get props => [recurringTransaction];
}
