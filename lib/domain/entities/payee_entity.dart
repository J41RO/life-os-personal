import 'package:equatable/equatable.dart';

class PayeeEntity extends Equatable {
  final int? id;
  final int userId;
  final String name;
  final String? type; // 'person', 'business', etc.
  final String? icon; // For future branded icons (Amazon, Netflix, etc.)
  final DateTime createdAt;
  final DateTime updatedAt;

  const PayeeEntity({
    this.id,
    required this.userId,
    required this.name,
    this.type,
    this.icon,
    required this.createdAt,
    required this.updatedAt,
  });

  PayeeEntity copyWith({
    int? id,
    int? userId,
    String? name,
    String? type,
    String? icon,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PayeeEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, userId, name, type, icon, createdAt, updatedAt];
}
