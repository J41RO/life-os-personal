import '../../domain/entities/payee_entity.dart';

class PayeeModel extends PayeeEntity {
  const PayeeModel({
    super.id,
    required super.userId,
    required super.name,
    super.type,
    super.icon,
    required super.createdAt,
    required super.updatedAt,
  });

  factory PayeeModel.fromJson(Map<String, dynamic> json) {
    return PayeeModel(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      type: json['type'],
      icon: json['icon'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'icon': icon,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Converts this model to an entity
  PayeeEntity toEntity() {
    return PayeeEntity(
      id: id,
      userId: userId,
      name: name,
      type: type,
      icon: icon,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
