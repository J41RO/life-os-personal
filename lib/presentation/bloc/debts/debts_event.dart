import 'package:equatable/equatable.dart';
import '../../../domain/entities/debt_entity.dart';

abstract class DebtsEvent extends Equatable {
  const DebtsEvent();

  @override
  List<Object?> get props => [];
}

class LoadDebtsEvent extends DebtsEvent {
  final int userId;
  const LoadDebtsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreateDebtEvent extends DebtsEvent {
  final DebtEntity debt;
  const CreateDebtEvent(this.debt);

  @override
  List<Object?> get props => [debt];
}

class MarkDebtNotificationAsSeenEvent extends DebtsEvent {
  final int debtId;

  const MarkDebtNotificationAsSeenEvent(this.debtId);

  @override
  List<Object> get props => [debtId];
}

class UpdateDebtEvent extends DebtsEvent {
  final DebtEntity debt;
  const UpdateDebtEvent(this.debt);

  @override
  List<Object?> get props => [debt];
}

class DeleteDebtEvent extends DebtsEvent {
  final int id;
  const DeleteDebtEvent(this.id);

  @override
  List<Object?> get props => [id];
}
