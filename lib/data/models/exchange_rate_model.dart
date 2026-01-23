import '../../domain/entities/exchange_rate_entity.dart';

class ExchangeRateModel extends ExchangeRateEntity {
  const ExchangeRateModel({
    super.id,
    required super.fromCurrency,
    required super.toCurrency,
    required super.rate,
    required super.date,
    required super.createdAt,
    super.isManual,
  });

  factory ExchangeRateModel.fromEntity(ExchangeRateEntity entity) {
    return ExchangeRateModel(
      id: entity.id,
      fromCurrency: entity.fromCurrency,
      toCurrency: entity.toCurrency,
      rate: entity.rate,
      date: entity.date,
      createdAt: entity.createdAt,
      isManual: entity.isManual,
    );
  }

  ExchangeRateEntity toEntity() {
    return ExchangeRateEntity(
      id: id,
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      rate: rate,
      date: date,
      createdAt: createdAt,
      isManual: isManual,
    );
  }

  factory ExchangeRateModel.fromMap(Map<String, dynamic> map) {
    return ExchangeRateModel(
      id: map['id'],
      fromCurrency: map['from_currency'],
      toCurrency: map['to_currency'],
      rate: map['rate'] is int ? (map['rate'] as int).toDouble() : map['rate'],
      date: DateTime.parse(map['date']),
      createdAt: DateTime.parse(map['created_at']),
      isManual: (map['is_manual'] as int?) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'from_currency': fromCurrency,
      'to_currency': toCurrency,
      'rate': rate,
      'date': date.toIso8601String().split('T')[0], // Store date only part
      'created_at': createdAt.toIso8601String(),
      'is_manual': isManual ? 1 : 0,
    };
  }
}
