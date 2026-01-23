import 'package:equatable/equatable.dart';

class ExchangeRateEntity extends Equatable {
  final int? id;
  final String fromCurrency;
  final String toCurrency;
  final double rate;
  final DateTime date;
  final DateTime createdAt;
  final bool isManual;

  const ExchangeRateEntity({
    this.id,
    required this.fromCurrency,
    required this.toCurrency,
    required this.rate,
    required this.date,
    required this.createdAt,
    this.isManual = false,
  });

  @override
  List<Object?> get props =>
      [id, fromCurrency, toCurrency, rate, date, createdAt, isManual];
}
