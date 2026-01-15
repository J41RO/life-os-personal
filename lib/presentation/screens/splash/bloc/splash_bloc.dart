import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/monitoring/domain/entities/app_status.dart';
import '../../../../features/monitoring/domain/usecases/check_startup_status_usecase.dart';
import 'splash_event.dart';
import 'splash_state.dart';
import '../../../../features/monitoring/domain/usecases/register_device_usecase.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final CheckStartupStatusUseCase checkStartupStatusUseCase;
  final RegisterDeviceUseCase registerDeviceUseCase;

  SplashBloc({
    required this.checkStartupStatusUseCase,
    required this.registerDeviceUseCase,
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
        // If not matched loop (mandatory), try to register/start trial
        if (status != AppUpdateStatus.mandatoryUpdate) {
          await registerDeviceUseCase();
          // We ignore the result (Fail Open/Silent)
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
}
