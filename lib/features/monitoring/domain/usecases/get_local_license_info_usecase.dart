import '../../domain/entities/device_registration_status.dart';
import '../../domain/repositories/device_repository.dart';

class GetLocalLicenseInfoUseCase {
  final DeviceRepository repository;

  GetLocalLicenseInfoUseCase(this.repository);

  Future<DeviceRegistrationStatus?> call() async {
    return await repository.getLocalLicenseInfo();
  }
}
