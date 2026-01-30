import 'package:equatable/equatable.dart';
import '../../../domain/usecases/get_budget_progress_use_case.dart';

abstract class BudgetState extends Equatable {
  const BudgetState();

  @override
  List<Object?> get props => [];
}

class BudgetInitial extends BudgetState {}

class BudgetLoading extends BudgetState {}

class BudgetsLoaded extends BudgetState {
  final List<BudgetProgress> progressList;
  const BudgetsLoaded(this.progressList);

  @override
  List<Object?> get props => [progressList];
}

class BudgetError extends BudgetState {
  final String message;
  const BudgetError(this.message);

  @override
  List<Object?> get props => [message];
}

class BudgetOperationSuccess extends BudgetState {}
