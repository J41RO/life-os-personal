import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/get_financial_summary.dart';
import '../../../../domain/usecases/get_user_profile.dart';
import '../../../../domain/usecases/update_user_profile.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../domain/entities/emergency_fund_status.dart';
import '../../../../domain/usecases/get_emergency_fund_status_use_case.dart';
import '../../../../domain/entities/financial_entities.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetFinancialSummary getFinancialSummary;
  final GetUserProfile getUserProfile;
  final UpdateUserProfile updateUserProfile;
  final GetEmergencyFundStatusUseCase getEmergencyFundStatus;

  DashboardBloc({
    required this.getFinancialSummary,
    required this.getUserProfile,
    required this.updateUserProfile,
    required this.getEmergencyFundStatus,
  }) : super(DashboardInitial()) {
    on<LoadDashboardData>(_onLoadDashboardData);
    on<TogglePrivacyMode>(_onTogglePrivacyMode);
  }

  Future<void> _onLoadDashboardData(
    LoadDashboardData event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());

    final results = await Future.wait([
      getFinancialSummary(NoParams()),
      getUserProfile(NoParams()),
      getEmergencyFundStatus(),
    ]);

    final summaryResult = results[0] as Either<Failure, FinancialSummary>;
    final userResult = results[1] as Either<Failure, UserProfile>;
    final emergencyResult = results[2] as Either<Failure, EmergencyFundStatus>;

    summaryResult.fold(
      (failure) =>
          emit(const DashboardError('Error al cargar datos financieros')),
      (summary) {
        userResult.fold(
          (failure) =>
              emit(const DashboardError('Error al cargar perfil de usuario')),
          (user) {
            // El fondo de emergencia es opcional visualmente, no bloquea el dashboard
            final emergencyStatus = emergencyResult.fold((_) => null, (s) => s);

            emit(
              DashboardLoaded(
                summary: summary,
                user: user,
                recentTransactions: summary.recentTransactions,
                emergencyFundStatus: emergencyStatus,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onTogglePrivacyMode(
    TogglePrivacyMode event,
    Emitter<DashboardState> emit,
  ) async {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      final newPrivacyLevel =
          currentState.user.privacyLevel == PrivacyLevel.private
          ? PrivacyLevel.public
          : PrivacyLevel.private;

      final updatedUser = currentState.user.copyWith(
        privacyLevel: newPrivacyLevel,
      );

      // Emitir estado optimista
      emit(
        DashboardLoaded(
          summary: currentState.summary,
          user: updatedUser,
          recentTransactions: currentState.recentTransactions,
        ),
      );

      // Guardar en el repositorio
      await updateUserProfile(updatedUser);
    }
  }
}
