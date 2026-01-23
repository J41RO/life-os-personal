import 'package:equatable/equatable.dart';
import 'category_entity.dart';

/// Entity representing a monthly budget for a specific category.
class BudgetEntity extends Equatable {
  /// Unique identifier of the budget.
  final int? id;

  /// ID of the user who owns this budget.
  final int userId;

  /// ID of the category this budget applies to.
  final int categoryId;

  /// The budgeted amount limit.
  final double amount;

  /// Amount rolled over from previous month (positive or negative).
  final double rolloverAmount;

  /// The month (1-12) of the budget.
  final int month;

  /// The year (e.g., 2024) of the budget.
  final int year;

  /// Timestamp when the budget was created.
  final DateTime createdAt;

  /// Timestamp when the budget was last updated.
  final DateTime updatedAt;

  // Optional - for joined queries
  /// The category associated with this budget.
  final CategoryEntity? category;

  /// Calculated amount spent in this category for the month.
  final double? spent; // calculated field

  /// Creates a [BudgetEntity].
  const BudgetEntity({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    this.rolloverAmount = 0.0,
    required this.month,
    required this.year,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.spent,
  });

  /// Calculates the percentage of the budget used.
  double get usagePercentage {
    if (spent == null || (amount + rolloverAmount) == 0) return 0.0;
    return (spent! / (amount + rolloverAmount));
  }

  /// Determines the status of the budget based on usage.
  BudgetStatus get status {
    final percentage = usagePercentage;
    if (percentage >= 1.0) return BudgetStatus.exceeded;
    if (percentage >= 0.8) return BudgetStatus.warning;
    return BudgetStatus.good;
  }

  /// Calculates the remaining amount in the budget.
  double get remaining {
    if (spent == null) return (amount + rolloverAmount);
    return (amount + rolloverAmount) - spent!;
  }

  /// Creates a copy of this entity with the given fields replaced.
  BudgetEntity copyWith({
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
    return BudgetEntity(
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

  @override
  List<Object?> get props => [
        id,
        userId,
        categoryId,
        amount,
        rolloverAmount,
        month,
        year,
        createdAt,
        updatedAt,
        category,
        spent,
      ];
}

/// Status of the budget based on spending.
enum BudgetStatus {
  /// Spending is well within limits (< 80%).
  good, // < 80%

  /// Spending is nearing the limit (80% - 99%).
  warning, // 80% - 99%

  /// Spending has exceeded the limit (>= 100%).
  exceeded, // >= 100%
}
