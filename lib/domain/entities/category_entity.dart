import 'package:equatable/equatable.dart';

/// Entidad de dominio para Categoría
class CategoryEntity extends Equatable {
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

  /// Parent category ID (null if root)
  final int? parentId;

  /// Whether the category is active
  final bool isActive;

  /// Order in which categories should be displayed
  final int displayOrder;

  /// Creation timestamp
  final DateTime createdAt;

  /// Last update timestamp
  final DateTime updatedAt;

  /// Creates a new [CategoryEntity] instance
  const CategoryEntity({
    this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.icon,
    this.color,
    this.parentId,
    this.isActive = true,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Verifica si es una categoría raíz (sin padre)
  bool get isRoot => parentId == null;

  /// Verifica si es una subcategoría
  bool get isSubcategory => parentId != null;

  /// Verifica si es categoría de ingreso
  bool get isIncome => type == 'income';

  /// Verifica si es categoría de gasto
  bool get isExpense => type == 'expense';

  /// Creates a copy of this entity with the given fields replaced with new values
  CategoryEntity copyWith({
    int? id,
    int? userId,
    String? name,
    String? type,
    String? icon,
    String? color,
    int? parentId,
    bool? isActive,
    int? displayOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      parentId: parentId ?? this.parentId,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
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
    return 'CategoryEntity(id: $id, name: $name, type: $type)';
  }
}
