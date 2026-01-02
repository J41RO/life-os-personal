import 'package:equatable/equatable.dart';
import '../../../domain/entities/budget_entity.dart';
import '../../../domain/usecases/budget/get_budget_progress_usecase.dart';
import '../../../domain/usecases/budget/check_budget_alert_usecase.dart';

/// Base class for Budget state
abstract class BudgetState extends Equatable {
  /// Constructor
  const BudgetState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class BudgetInitial extends BudgetState {
  /// Constructor
  const BudgetInitial();
}

/// Loading state
class BudgetLoading extends BudgetState {
  /// Constructor
  const BudgetLoading();
}

/// State when budget is created
class BudgetCreated extends BudgetState {
  /// Created budget
  final BudgetEntity budget;

  /// Constructor
  const BudgetCreated(this.budget);

  @override
  List<Object?> get props => [budget];
}

/// State when budgets are loaded
class BudgetsLoaded extends BudgetState {
  /// List of budgets
  final List<BudgetEntity> budgets;

  /// Constructor
  const BudgetsLoaded(this.budgets);

  @override
  List<Object?> get props => [budgets];
}

/// State when budget progress is loaded
class BudgetProgressLoaded extends BudgetState {
  /// Budget progress
  final BudgetProgress progress;

  /// Constructor
  const BudgetProgressLoaded(this.progress);

  @override
  List<Object?> get props => [progress];
}

/// State when budget alerts are loaded
class BudgetAlertsLoaded extends BudgetState {
  /// List of alerts
  final List<BudgetAlert> alerts;

  /// Constructor
  const BudgetAlertsLoaded(this.alerts);

  @override
  List<Object?> get props => [alerts];
}

/// State when budget is deactivated
class BudgetDeactivated extends BudgetState {
  /// Deactivated budget
  final BudgetEntity budget;

  /// Constructor
  const BudgetDeactivated(this.budget);

  @override
  List<Object?> get props => [budget];
}

/// Error state
class BudgetError extends BudgetState {
  /// Error message
  final String message;

  /// Constructor
  const BudgetError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when no budgets found
class BudgetsEmpty extends BudgetState {
  /// Constructor
  const BudgetsEmpty();
}
