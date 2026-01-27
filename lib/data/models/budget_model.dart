import '../../domain/entities/budget_entity.dart';
import '../../domain/entities/category_entity.dart';

/// Data model for [BudgetEntity], enabling JSON serialization.
class BudgetModel extends BudgetEntity {
  /// Creates a [BudgetModel].
  const BudgetModel({
    super.id,
    required super.userId,
    required super.categoryId,
    required super.amount,
    super.rolloverAmount = 0.0,
    required super.month,
    required super.year,
    required super.createdAt,
    required super.updatedAt,
    super.category,
    super.spent,
  });

  /// Creates a [BudgetModel] from a JSON map.
  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as int?,
      userId: json['user_id'] as int,
      categoryId: json['category_id'] as int,
      amount: (json['amount'] as num).toDouble(),
      rolloverAmount: (json['rollover_amount'] as num?)?.toDouble() ?? 0.0,
      month: json['month'] as int,
      year: json['year'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      category: json['category_name'] != null
          ? CategoryEntity(
              id: json['category_id'] as int,
              userId: json['user_id'] as int,
              name: json['category_name'] as String,
              icon: json['category_icon'] as String,
              color: json['category_color'] as String,
              type: json['category_type'] as String,
              parentId: json['category_parent_id'] as int?,
              isActive: (json['category_is_active'] as int?) == 1,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            )
          : null,
      spent: json['spent'] != null ? (json['spent'] as num).toDouble() : null,
    );
  }

  /// Converts the model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'rollover_amount': rolloverAmount,
      'month': month,
      'year': year,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Creates a [BudgetModel] from a [BudgetEntity].
  factory BudgetModel.fromEntity(BudgetEntity entity) {
    return BudgetModel(
      id: entity.id,
      userId: entity.userId,
      categoryId: entity.categoryId,
      amount: entity.amount,
      rolloverAmount: entity.rolloverAmount,
      month: entity.month,
      year: entity.year,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      category: entity.category,
      spent: entity.spent,
    );
  }
  @override
  BudgetModel copyWith({
    int? id,
    int? userId,
    int? categoryId,
    double? amount,
    double? rolloverAmount,
    int? month,
    int? year,
    DateTime? createdAt,
    DateTime? updatedAt,
    CategoryEntity? category,
    double? spent,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      rolloverAmount: rolloverAmount ?? this.rolloverAmount,
      month: month ?? this.month,
      year: year ?? this.year,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      spent: spent ?? this.spent,
    );
  }
}
