import 'package:equatable/equatable.dart';

class DeviceRegistrationStatus extends Equatable {
  final String status; // 'trial', 'expired', etc.
  final int daysRemaining;
  final bool isPro;
  final DateTime trialEndsAt;

  const DeviceRegistrationStatus({
    required this.status,
    required this.daysRemaining,
    required this.isPro,
    required this.trialEndsAt,
  });

  @override
  List<Object?> get props => [status, daysRemaining, isPro, trialEndsAt];
}
