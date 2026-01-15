import '../../domain/entities/device_registration_status.dart';

class DeviceRegistrationStatusModel extends DeviceRegistrationStatus {
  const DeviceRegistrationStatusModel({
    required super.status,
    required super.daysRemaining,
    required super.isPro,
    required super.trialEndsAt,
  });

  factory DeviceRegistrationStatusModel.fromJson(Map<String, dynamic> json) {
    return DeviceRegistrationStatusModel(
      status: json['status'],
      daysRemaining: json['days_remaining'],
      isPro: json['is_pro'],
      trialEndsAt: DateTime.parse(json['trial_ends_at']),
    );
  }
}
