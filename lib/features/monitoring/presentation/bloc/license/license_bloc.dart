import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_finance/features/monitoring/domain/repositories/device_repository.dart';
import 'package:personal_finance/features/monitoring/domain/usecases/get_local_license_info_usecase.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_event.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_state.dart';

class LicenseBloc extends Bloc<LicenseEvent, LicenseState> {
  final GetLocalLicenseInfoUseCase getLocalLicenseInfo;
  final DeviceRepository deviceRepository; // Added DeviceRepository dependency

  LicenseBloc(
      {required this.getLocalLicenseInfo, required this.deviceRepository})
      : super(LicenseInitial()) {
    // Updated constructor
    on<CheckLicenseStatus>(_onCheckLicenseStatus);
    on<PurchasePlan>(_onPurchasePlan); // Added new event handler
  }

  Future<void> _onCheckLicenseStatus(
    CheckLicenseStatus event,
    Emitter<LicenseState> emit,
  ) async {
    // 1. Try to get local info first (fast) to show UI immediately
    final localInfo = await deviceRepository.getLocalLicenseInfo();
    if (localInfo != null) {
      emit(LicenseLoaded(localInfo));
    }

    // 2. Always sync with backend to get latest status (e.g. after purchase)
    final result = await deviceRepository.registerDevice();
    result.fold(
      (failure) {
        // If we have no local info and backend fails, we could emit error.
        // For now, we rely on local info if available.
        if (localInfo == null) {
          // emit(LicenseError(failure.message)); // Optional
        }
      },
      (remoteInfo) {
        // Emit new state with fresh data from backend
        emit(LicenseLoaded(remoteInfo));
      },
    );
  }

  Future<void> _onPurchasePlan(
    PurchasePlan event,
    Emitter<LicenseState> emit,
  ) async {
    await deviceRepository.launchPaymentSession(
        planKey: event.planKey); // Added new method
  }
}
