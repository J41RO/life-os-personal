import 'package:equatable/equatable.dart';

abstract class SecurityEvent extends Equatable {
  const SecurityEvent();

  @override
  List<Object> get props => [];
}

/// Checks if a PIN is already set to determine initial state.
class CheckAuthStatus extends SecurityEvent {
  const CheckAuthStatus();
}

/// Sets a new PIN.
class SetPin extends SecurityEvent {
  final String pin;

  const SetPin(this.pin);

  @override
  List<Object> get props => [pin];
}

/// Verifies an entered PIN.
class VerifyPin extends SecurityEvent {
  final String pin;

  const VerifyPin(this.pin);

  @override
  List<Object> get props => [pin];
}

/// Triggers biometric authentication.
class AuthenticateBiometrics extends SecurityEvent {
  const AuthenticateBiometrics();
}

/// Logs out / Locks the session.
class LogOut extends SecurityEvent {
  const LogOut();
}
