import 'package:equatable/equatable.dart';
import '../../../../domain/entities/budget_entity.dart';

abstract class BudgetState extends Equatable {
  const BudgetState();

  @override
  List<Object?> get props => [];
}

class BudgetInitial extends BudgetState {}

class BudgetLoading extends BudgetState {}

class BudgetLoaded extends BudgetState {
  final List<BudgetEntity> budgets;
  final double totalBudgeted;
  final double totalSpent;

  const BudgetLoaded({
    required this.budgets,
    required this.totalBudgeted,
    required this.totalSpent,
  });

  @override
  List<Object?> get props => [budgets, totalBudgeted, totalSpent];
}

class BudgetError extends BudgetState {
  final String message;

  const BudgetError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State emitted when an action (Create, Update, Delete) is successful.
/// The UI should listen for this to show a snackbar or navigate back,
/// and then likely trigger a reload of the list.
class BudgetActionSuccess extends BudgetState {
  final String message;

  const BudgetActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
