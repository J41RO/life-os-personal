import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';

/// Modelo de datos para Categoría
class CategoryModel extends Equatable {
  /// Unique identifier
  final int? id;

  /// User owner ID
  final int userId;

  /// Category name
  final String name;

  /// Category type ('income' or 'expense')
  final String type;

  /// Optional icon name
  final String? icon;

  /// Optional hex color code
  final String? color;

  /// Parent category ID
  final int? parentId;

  /// Active status (1 or 0)
  final int isActive;

  /// Order in which categories should be displayed
  final int displayOrder;

  /// Creation timestamp (ISO 8601)
  final String createdAt;

  /// Last update timestamp (ISO 8601)
  final String updatedAt;

  /// Creates a new [CategoryModel] instance
  const CategoryModel({
    this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.icon,
    this.color,
    this.parentId,
    required this.isActive,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a [CategoryModel] from a Map (Database)
  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      name: map['name'] as String,
      type: map['type'] as String,
      icon: map['icon'] as String?,
      color: map['color'] as String?,
      parentId: map['parent_id'] as int?,
      isActive: map['is_active'] as int,
      displayOrder: map['display_order'] as int? ?? 0,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  /// Converts this [CategoryModel] to a Map (Database)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (parentId != null) 'parent_id': parentId,
      'is_active': isActive,
      'display_order': displayOrder,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Creates a [CategoryModel] from a [CategoryEntity]
  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      type: entity.type,
      icon: entity.icon,
      color: entity.color,
      parentId: entity.parentId,
      isActive: entity.isActive ? 1 : 0,
      displayOrder: entity.displayOrder,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }

  /// Converts this [CategoryModel] to a [CategoryEntity]
  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      userId: userId,
      name: name,
      type: type,
      icon: icon,
      color: color,
      parentId: parentId,
      isActive: isActive == 1,
      displayOrder: displayOrder,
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
        icon,
        color,
        parentId,
        isActive,
        displayOrder,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, type: $type)';
  }
}
