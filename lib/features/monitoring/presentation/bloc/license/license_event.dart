import 'package:equatable/equatable.dart';

abstract class LicenseEvent extends Equatable {
  const LicenseEvent();

  @override
  List<Object> get props => [];
}

class CheckLicenseStatus extends LicenseEvent {}

class PurchasePlan extends LicenseEvent {
  final String planKey;

  const PurchasePlan(this.planKey);

  @override
  List<Object> get props => [planKey];
}
