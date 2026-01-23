import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

/// Modelo de datos para Usuario
///
/// Maneja la conversión entre la base de datos (Map) y la entidad de dominio.
class UserModel extends Equatable {
  /// The unique identifier of the user
  final int? id;

  /// The full name of the user
  final String fullName;

  /// The birth date of the user (ISO 8601 string)
  final String birthDate;

  /// The country of residence
  final String country;

  /// The currency code (e.g., 'USD', 'COP')
  final String currency;

  /// Whether to show budget alerts (1 or 0)
  final int isBudgetAlertsEnabled;

  /// Creation timestamp (ISO 8601 string)
  final String createdAt;

  /// Last update timestamp (ISO 8601 string)
  final String updatedAt;

  /// Creates a new [UserModel] instance
  const UserModel({
    this.id,
    required this.fullName,
    required this.birthDate,
    required this.country,
    required this.currency,
    this.isBudgetAlertsEnabled = 1,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convierte de Map (database) a Model
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      birthDate: map['birth_date'] as String,
      country: map['country'] as String,
      currency: map['currency'] as String,
      isBudgetAlertsEnabled: (map['is_budget_alerts_enabled'] as int?) ?? 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  /// Convierte de Model a Map (database)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'full_name': fullName,
      'birth_date': birthDate,
      'country': country,
      'currency': currency,
      'is_budget_alerts_enabled': isBudgetAlertsEnabled,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Convierte de Entity a Model
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      fullName: entity.fullName,
      birthDate: entity.birthDate.toIso8601String().split('T')[0], // YYYY-MM-DD
      country: entity.country,
      currency: entity.currency,
      isBudgetAlertsEnabled: entity.isBudgetAlertsEnabled ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  /// Convierte de Model a Entity
  UserEntity toEntity() {
    return UserEntity(
      id: id,
      fullName: fullName,
      birthDate: DateTime.parse(birthDate),
      country: country,
      currency: currency,
      isBudgetAlertsEnabled: isBudgetAlertsEnabled == 1,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        birthDate,
        country,
        currency,
        isBudgetAlertsEnabled,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'UserModel(id: $id, fullName: $fullName, country: $country)';
  }
}
