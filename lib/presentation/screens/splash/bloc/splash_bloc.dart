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
    // 1. Check if we already claimed or skipped to avoid network calls every time
    final successStored =
        sharedPreferences.getBool('founders_success_shown') ?? false;
    if (successStored) return;

    // 2. Try to Claim
    final deviceUuid = sharedPreferences.getString('device_uuid');
    if (deviceUuid != null) {
      final result = await foundersService.claimFounderSlot(deviceUuid);
      if (result.success && result.slot != null && !result.alreadyFounder) {
        // New Founder! Show Welcome
        emit(SplashFoundersSuccess(result.slot!));

        // Mark as shown so we don't show it again on next reboot
        await sharedPreferences.setBool('founders_success_shown', true);

        // Wait for user interaction or short delay if handled by UI
      } else if (result.alreadyFounder) {
        // Already a founder but maybe reinstall?
        await sharedPreferences.setBool('founders_success_shown', true);
      }
    }
  }
}
