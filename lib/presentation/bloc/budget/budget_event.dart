import 'package:equatable/equatable.dart';

/// Base class for Budget events
abstract class BudgetEvent extends Equatable {
  /// Constructor
  const BudgetEvent();

  @override
  List<Object?> get props => [];
}

/// Event to create a budget
class CreateBudgetEvent extends BudgetEvent {
  /// User ID
  final int userId;

  /// Category ID
  final int categoryId;

  /// Amount
  final double amount;

  /// Period
  final String period;

  /// Start Date
  final DateTime startDate;

  /// End Date
  final DateTime endDate;

  /// Constructor
  const CreateBudgetEvent({
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.period,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [
        userId,
        categoryId,
        amount,
        period,
        startDate,
        endDate,
      ];
}

/// Event to get user budgets
class GetUserBudgetsEvent extends BudgetEvent {
  /// User ID
  final int userId;

  /// Period
  final String? period;

  /// Active only flag
  final bool activeOnly;

  /// Constructor
  const GetUserBudgetsEvent({
    required this.userId,
    this.period,
    this.activeOnly = true,
  });

  @override
  List<Object?> get props => [userId, period, activeOnly];
}

/// Event to get budget progress
class GetBudgetProgressEvent extends BudgetEvent {
  /// Budget ID
  final int budgetId;

  /// Constructor
  const GetBudgetProgressEvent(this.budgetId);

  @override
  List<Object?> get props => [budgetId];
}

/// Event to check budget alerts
class CheckBudgetAlertsEvent extends BudgetEvent {
  /// User ID
  final int userId;

  /// Constructor
  const CheckBudgetAlertsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to deactivate a budget
class DeactivateBudgetEvent extends BudgetEvent {
  /// Budget ID
  final int budgetId;

  /// Constructor
  const DeactivateBudgetEvent(this.budgetId);

  @override
  List<Object?> get props => [budgetId];
}
