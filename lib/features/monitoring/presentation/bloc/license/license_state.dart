import 'package:equatable/equatable.dart';

import 'package:personal_finance/features/monitoring/domain/entities/device_registration_status.dart';

abstract class LicenseState extends Equatable {
  const LicenseState();

  @override
  List<Object?> get props => [];
}

class LicenseInitial extends LicenseState {}

class LicenseLoaded extends LicenseState {
  final DeviceRegistrationStatus status;

  const LicenseLoaded(this.status);

  @override
  List<Object?> get props => [status];
}
