import 'package:equatable/equatable.dart';
import '../../domain/entities/account_entity.dart';

/// Modelo de datos para Cuenta
class AccountModel extends Equatable {
  /// Unique identifier of the account
  final int? id;

  /// ID of the user who owns this account
  final int userId;

  /// Name of the account
  final String name;

  /// Type of account
  final String type;

  /// Current balance
  final double balance;

  /// Initial balance
  final double initialBalance;

  /// Currency code
  final String currency;

  /// Optional icon
  final String? icon;

  /// Optional color
  final String? color;

  /// Active status (1 for active, 0 for inactive in SQLite)
  final int isActive;

  /// Creation timestamp (ISO 8601 string)
  final String createdAt;

  /// Last update timestamp (ISO 8601 string)
  final String updatedAt;

  /// Creates a new [AccountModel] instance
  const AccountModel({
    this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.balance,
    required this.initialBalance,
    required this.currency,
    this.icon,
    this.color,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convierte de Map (database) a Model
  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      name: map['name'] as String,
      type: map['type'] as String,
      balance: (map['balance'] as num).toDouble(),
      initialBalance: (map['initial_balance'] as num).toDouble(),
      currency: map['currency'] as String,
      icon: map['icon'] as String?,
      color: map['color'] as String?,
      isActive: map['is_active'] as int,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  /// Convierte de Model a Map (database)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'balance': balance,
      'initial_balance': initialBalance,
      'currency': currency,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Convierte de Entity a Model
  factory AccountModel.fromEntity(AccountEntity entity) {
    return AccountModel(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      type: entity.type,
      balance: entity.balance,
      initialBalance: entity.initialBalance,
      currency: entity.currency,
      icon: entity.icon,
      color: entity.color,
      isActive: entity.isActive ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  /// Convierte de Model a Entity
  AccountEntity toEntity() {
    return AccountEntity(
      id: id,
      userId: userId,
      name: name,
      type: type,
      balance: balance,
      initialBalance: initialBalance,
      currency: currency,
      icon: icon,
      color: color,
      isActive: isActive == 1,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        type,
        balance,
        initialBalance,
        currency,
        icon,
        color,
        isActive,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'AccountModel(id: $id, name: $name, balance: $balance $currency)';
  }
}
