import 'package:equatable/equatable.dart';
import '../../../domain/entities/financial_entities.dart';

abstract class CreateAccountEvent extends Equatable {
  const CreateAccountEvent();

  @override
  List<Object> get props => [];
}

class CreateAccountSubmitted extends CreateAccountEvent {
  final Account account;

  const CreateAccountSubmitted(this.account);

  @override
  List<Object> get props => [account];
}
