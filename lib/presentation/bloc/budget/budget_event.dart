import 'package:equatable/equatable.dart';
import '../../../domain/entities/financial_entities.dart';

abstract class BudgetEvent extends Equatable {
  const BudgetEvent();

  @override
  List<Object?> get props => [];
}

class LoadBudgets extends BudgetEvent {
  final String userId;
  const LoadBudgets(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreateBudget extends BudgetEvent {
  final Budget budget;
  const CreateBudget(this.budget);

  @override
  List<Object?> get props => [budget];
}

class DeleteBudget extends BudgetEvent {
  final String budgetId;
  final String userId;
  const DeleteBudget(this.budgetId, this.userId);

  @override
  List<Object?> get props => [budgetId, userId];
}
