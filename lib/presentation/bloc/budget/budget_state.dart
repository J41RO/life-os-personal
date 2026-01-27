import 'package:equatable/equatable.dart';
import '../../../../domain/entities/budget_entity.dart';

/// Base class for budget states
abstract class BudgetState extends Equatable {
  /// Constructor
  const BudgetState();

  @override
  List<Object?> get props => [];
}

/// Initial state of the budget bloc
class BudgetInitial extends BudgetState {}

/// State indicating that a budget operation is in progress
class BudgetLoading extends BudgetState {}

/// State indicating that budgets have been loaded successfully
class BudgetLoaded extends BudgetState {
  /// List of budgets
  final List<BudgetEntity> budgets;

  /// Total amount budgeted
  final double totalBudgeted;

  /// Total amount spent
  final double totalSpent;

  /// Identifiers of notifications that have been seen/dismissed by the user
  /// Format: "${budget.id}_${year}_${month}"
  final List<String> seenNotificationKeys;

  /// Constructor
  const BudgetLoaded({
    required this.budgets,
    required this.totalBudgeted,
    required this.totalSpent,
    this.seenNotificationKeys = const [],
  });

  @override
  List<Object?> get props =>
      [budgets, totalBudgeted, totalSpent, seenNotificationKeys];
}

/// State indicating an error occurred
class BudgetError extends BudgetState {
  /// Error message
  final String message;

  /// Constructor
  const BudgetError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State emitted when an action (Create, Update, Delete) is successful.
/// The UI should listen for this to show a snackbar or navigate back,
/// and then likely trigger a reload of the list.
class BudgetActionSuccess extends BudgetState {
  /// Success message
  final String message;

  /// Constructor
  const BudgetActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
