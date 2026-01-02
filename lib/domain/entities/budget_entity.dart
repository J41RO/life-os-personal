import 'package:equatable/equatable.dart';

/// Entity representing a Budget
class BudgetEntity extends Equatable {
  /// Unique identifier
  final int? id;

  /// User ID
  final int userId;

  /// Category ID
  final int categoryId;

  /// Budget amount limit
  final double amount;

  /// Budget period (monthly, weekly, yearly, custom)
  final String period;

  /// Start date of the budget
  final DateTime startDate;

  /// End date of the budget
  final DateTime endDate;

  /// Whether the budget is active
  final bool isActive;

  /// Creation timestamp
  final DateTime createdAt;

  /// Last update timestamp
  final DateTime updatedAt;

  /// Constructor
  const BudgetEntity({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.period,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create copy with some changes
  BudgetEntity copyWith({
    int? id,
    int? userId,
    int? categoryId,
    double? amount,
    String? period,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BudgetEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        categoryId,
        amount,
        period,
        startDate,
        endDate,
        isActive,
        createdAt,
        updatedAt,
      ];
}
