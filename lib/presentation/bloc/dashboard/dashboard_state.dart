import 'package:equatable/equatable.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../domain/entities/financial_entities.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final FinancialSummary summary;
  final UserProfile user;

  const DashboardLoaded({required this.summary, required this.user});

  @override
  List<Object?> get props => [summary, user];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
