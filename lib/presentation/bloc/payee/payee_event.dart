part of 'payee_bloc.dart';

abstract class PayeeEvent extends Equatable {
  const PayeeEvent();

  @override
  List<Object> get props => [];
}

class LoadPayees extends PayeeEvent {
  final int userId;
  const LoadPayees(this.userId);
  @override
  List<Object> get props => [userId];
}

class CreatePayee extends PayeeEvent {
  final PayeeEntity payee;
  const CreatePayee(this.payee);
  @override
  List<Object> get props => [payee];
}

class UpdatePayee extends PayeeEvent {
  final PayeeEntity payee;
  const UpdatePayee(this.payee);
  @override
  List<Object> get props => [payee];
}

class DeletePayee extends PayeeEvent {
  final int payeeId;
  const DeletePayee(this.payeeId);
  @override
  List<Object> get props => [payeeId];
}
