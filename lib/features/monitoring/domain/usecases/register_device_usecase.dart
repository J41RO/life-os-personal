import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/device_registration_status.dart';
import '../repositories/device_repository.dart';

class RegisterDeviceUseCase {
  final DeviceRepository repository;

  RegisterDeviceUseCase(this.repository);

  Future<Either<Failure, DeviceRegistrationStatus>> call() async {
    return await repository.registerDevice();
  }
}
