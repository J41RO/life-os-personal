import 'package:equatable/equatable.dart';

abstract class ExchangeRateEvent extends Equatable {
  const ExchangeRateEvent();

  @override
  List<Object> get props => [];
}

class GetExchangeRatesHistoryEvent extends ExchangeRateEvent {}

class SaveExchangeRateEvent extends ExchangeRateEvent {
  final String fromCurrency;
  final String toCurrency;
  final double rate;
  final DateTime date;

  const SaveExchangeRateEvent({
    required this.fromCurrency,
    required this.toCurrency,
    required this.rate,
    required this.date,
  });

  @override
  List<Object> get props => [fromCurrency, toCurrency, rate, date];
}
