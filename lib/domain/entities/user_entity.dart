import 'package:equatable/equatable.dart';

/// Entidad de dominio para Usuario
///
/// Representa el concepto "puro" de usuario en la lógica de negocio.
/// No tiene conocimiento de cómo se almacena o persiste.
class UserEntity extends Equatable {
  /// The unique identifier of the user
  final int? id;

  /// The unique UUID of the user (for external systems)
  final String? uuid;

  /// The full name of the user
  final String fullName;

  /// The birth date of the user
  final DateTime birthDate;

  /// The country of residence
  final String country;

  /// The currency code (e.g., 'USD', 'COP')
  final String currency;

  /// Whether to show budget alerts
  final bool isBudgetAlertsEnabled;

  /// Creation timestamp
  final DateTime createdAt;

  /// Last update timestamp
  final DateTime updatedAt;

  /// Creates a new [UserEntity] instance
  const UserEntity({
    this.id,
    this.uuid,
    required this.fullName,
    required this.birthDate,
    required this.country,
    required this.currency,
    this.isBudgetAlertsEnabled = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calcula la edad del usuario
  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;

    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  /// Copia con cambios
  UserEntity copyWith({
    int? id,
    String? uuid,
    String? fullName,
    DateTime? birthDate,
    String? country,
    String? currency,
    bool? isBudgetAlertsEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      fullName: fullName ?? this.fullName,
      birthDate: birthDate ?? this.birthDate,
      country: country ?? this.country,
      currency: currency ?? this.currency,
      isBudgetAlertsEnabled:
          isBudgetAlertsEnabled ?? this.isBudgetAlertsEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        uuid,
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
    return 'UserEntity(id: $id, fullName: $fullName, country: $country)';
  }
}
