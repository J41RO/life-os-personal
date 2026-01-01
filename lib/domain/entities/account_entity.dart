import 'package:equatable/equatable.dart';

/// Entidad de dominio para Cuenta bancaria/efectivo
class AccountEntity extends Equatable {
  /// Unique identifier of the account
  final int? id;

  /// ID of the user who owns this account
  final int userId;

  /// Name of the account (e.g., 'Bank of America', 'Wallet')
  final String name;

  /// Type of account (e.g., 'bank', 'cash', 'credit_card')
  final String type;

  /// Current balance of the account
  final double balance;

  /// Initial balance when the account was created
  final double initialBalance;

  /// Currency code (e.g., 'USD', 'COP')
  final String currency;

  /// Optional icon identifier
  final String? icon;

  /// Optional color code (hex)
  final String? color;

  /// Whether the account is active or archived
  final bool isActive;

  /// Creation timestamp
  final DateTime createdAt;

  /// Last update timestamp
  final DateTime updatedAt;

  /// Creates a new [AccountEntity] instance
  const AccountEntity({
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

  /// Calcula la diferencia entre balance actual y inicial
  double get balanceDifference => balance - initialBalance;

  /// Verifica si la cuenta tiene saldo positivo
  bool get hasPositiveBalance => balance > 0;

  /// Copia con cambios
  AccountEntity copyWith({
    int? id,
    int? userId,
    String? name,
    String? type,
    double? balance,
    double? initialBalance,
    String? currency,
    String? icon,
    String? color,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      initialBalance: initialBalance ?? this.initialBalance,
      currency: currency ?? this.currency,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    return 'AccountEntity(id: $id, name: $name, balance: $balance $currency)';
  }
}
