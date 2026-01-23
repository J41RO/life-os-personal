import 'package:equatable/equatable.dart';

abstract class ExchangeRateState extends Equatable {
  const ExchangeRateState();

  @override
  List<Object> get props => [];
}

class ExchangeRateInitial extends ExchangeRateState {}

class ExchangeRateLoading extends ExchangeRateState {}

class ExchangeRateLoaded extends ExchangeRateState {
  final List<Map<String, dynamic>> history;

  const ExchangeRateLoaded(this.history);

  @override
  List<Object> get props => [history];
}

class ExchangeRateError extends ExchangeRateState {
  final String message;

  const ExchangeRateError(this.message);

  @override
  List<Object> get props => [message];
}

class ExchangeRateSaved extends ExchangeRateState {}
