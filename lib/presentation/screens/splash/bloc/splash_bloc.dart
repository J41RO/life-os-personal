import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/monitoring/domain/entities/app_status.dart';
import '../../../../features/monitoring/domain/usecases/check_startup_status_usecase.dart';
import 'splash_event.dart';
import 'splash_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/founders_service.dart';
import '../../../../features/monitoring/domain/usecases/register_device_usecase.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final CheckStartupStatusUseCase checkStartupStatusUseCase;
  final RegisterDeviceUseCase registerDeviceUseCase;
  final FoundersService foundersService;
  final SharedPreferences sharedPreferences;

  SplashBloc({
    required this.checkStartupStatusUseCase,
    required this.registerDeviceUseCase,
    required this.foundersService,
    required this.sharedPreferences,
  }) : super(SplashInitial()) {
    on<AppStarted>(_onAppStarted);
  }

  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<SplashState> emit,
  ) async {
    emit(SplashLoading());

    // 1. Minimum Splash Duration (UX)
    await Future.delayed(const Duration(seconds: 2));

    // 2. Check Version
    final result = await checkStartupStatusUseCase();

    await result.fold(
      (failure) async {
        // Fail Open: If error/offline, allow navigation
        emit(const SplashDone(canNavigate: true));
      },
      (status) async {
        // TICKET-050: Silent Device Registration
        if (status != AppUpdateStatus.mandatoryUpdate) {
          await registerDeviceUseCase();
          // FOUNDERS: Check & Claim Logic
          await _checkFoundersStatus(emit);
        }

        switch (status) {
          case AppUpdateStatus.mandatoryUpdate:
            emit(SplashBlockUpdate());
            break;
          case AppUpdateStatus.optionalUpdate:
            // TODO: Pass real version from result if needed, or generic
            emit(const SplashShowUpdateMessage('Nueva Versión'));
            break;
          case AppUpdateStatus.upToDate:
          case AppUpdateStatus.maintenanceMode:
            emit(const SplashDone(canNavigate: true));
            break;
        }
      },
    );
  }

  Future<void> _checkFoundersStatus(Emitter<SplashState> emit) async {
    // 1. Check Status ONLY (Do not claim yet)
    final deviceUuid = sharedPreferences.getString('device_uuid');
    if (deviceUuid != null) {
      // First, check if ALREADY claimed locally to save network (opt)
      // But for security, we should ping server or check local flag.
      // Let's assume we ping server status.

      // We need a way to check if 'I am founder' without claiming.
      // The current API 'claim' handles both check and claim.
      // Ideally we should use 'status' endpoint but that gives global status.
      // Or we can try to claim and if it says "MISSING_NAME", we know we need input?
      // But the current API claims immediately if data is missing (as optional).
      // So we must change the flow:

      // A) Check if we already have the flag locally?
      final isFounderLocal = sharedPreferences.getBool('is_founder') ?? false;
      if (isFounderLocal) {
        emit(const SplashDone(canNavigate: true));
        return;
      }

      // B) Check global status to see if slots are open
      final status = await foundersService.checkStatus();
      if (status.isOpen && status.slotsRemaining > 0) {
        // It's open! Suggest joining.
        // But wait, what if I AM already a founder but cleared cache?
        // The 'claim' endpoint handles idempotency (returns success if already founder).

        // STRATEGY:
        // Navigate to Join Screen.
        // Join Screen calls claim.
        // If claim returns "Already Founder", it handles it gracefully.
        // If claim returns "Success (New)", it handles it.

        emit(SplashFoundersAvailable());
      } else {
        // Closed or Error
        emit(const SplashDone(canNavigate: true));
      }
    } else {
      emit(const SplashDone(canNavigate: true));
    }
  }
}
