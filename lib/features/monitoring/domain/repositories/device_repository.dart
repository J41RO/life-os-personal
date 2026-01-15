import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/device_registration_status.dart';

abstract class DeviceRepository {
  Future<Either<Failure, DeviceRegistrationStatus>> registerDevice();
  Future<DeviceRegistrationStatus?> getLocalLicenseInfo();
  Future<void> launchPaymentSession({required String planKey});
}
