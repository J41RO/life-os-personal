import 'package:equatable/equatable.dart';

abstract class BudgetEvent extends Equatable {
  const BudgetEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load monthly budgets
class GetMonthlyBudgetsEvent extends BudgetEvent {
  final int userId;
  final int year;
  final int month;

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
  final int userId;
  final int categoryId;
  final double amount;
  final int month;
  final int year;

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
  final int budgetId;

  const DeleteBudgetEvent(this.budgetId);

  @override
  List<Object?> get props => [budgetId];
}

/// Event to calculate budget summary
class CalculateBudgetSummaryEvent extends BudgetEvent {
  final int userId;
  final int year;
  final int month;

  const CalculateBudgetSummaryEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
}
