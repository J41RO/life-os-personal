import 'package:equatable/equatable.dart';

/// Base class for Budget events
abstract class BudgetEvent extends Equatable {
  /// Constructor
  const BudgetEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load monthly budgets
class GetMonthlyBudgetsEvent extends BudgetEvent {
  /// User ID
  final int userId;

  /// Year to load
  final int year;

  /// Month to load
  final int month;

  /// Constructor
  const GetMonthlyBudgetsEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
}

/// Event to create or update a budget
class CreateOrUpdateBudgetEvent extends BudgetEvent {
  /// User ID
  final int userId;

  /// Category ID
  final int categoryId;

  /// Budget amount
  final double amount;

  /// Month
  final int month;

  /// Year
  final int year;

  /// Constructor
  const CreateOrUpdateBudgetEvent({
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
  });

  @override
  List<Object?> get props => [userId, categoryId, amount, month, year];
}

/// Event to delete a budget
class DeleteBudgetEvent extends BudgetEvent {
  /// Budget ID
  final int budgetId;

  /// Constructor
  const DeleteBudgetEvent(this.budgetId);

  @override
  List<Object?> get props => [budgetId];
}

/// Event to calculate budget summary
class CalculateBudgetSummaryEvent extends BudgetEvent {
  /// User ID
  final int userId;

  /// Year
  final int year;

  /// Month
  final int month;

  /// Constructor
  const CalculateBudgetSummaryEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
}

/// Event to mark a budget notification as seen
class MarkBudgetNotificationAsSeenEvent extends BudgetEvent {
  /// Budget ID to mark as seen
  final int budgetId;

  /// Constructor
  const MarkBudgetNotificationAsSeenEvent(this.budgetId);

  @override
  List<Object?> get props => [budgetId];
}

/// Event to copy budgets from previous month
class CopyBudgetsEvent extends BudgetEvent {
  /// User ID
  final int userId;

  /// Target Year
  final int year;

  /// Target Month
  final int month;

  /// Constructor
  const CopyBudgetsEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
}
