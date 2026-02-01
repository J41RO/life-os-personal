import 'package:equatable/equatable.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../domain/entities/financial_entities.dart';

import '../../../../domain/entities/emergency_fund_status.dart';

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
  final List<Transaction> recentTransactions;
  final EmergencyFundStatus? emergencyFundStatus;

  const DashboardLoaded({
    required this.summary,
    required this.user,
    required this.recentTransactions,
    this.emergencyFundStatus,
  });

  @override
  List<Object?> get props => [
    summary,
    user,
    recentTransactions,
    emergencyFundStatus,
  ];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
