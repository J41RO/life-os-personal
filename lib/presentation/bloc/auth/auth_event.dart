part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {}

class AuthOnboardingCompleted extends AuthEvent {
  final UserProfile user;
  final DateTime birthDate;
  final String pin;

  const AuthOnboardingCompleted({
    required this.user,
    required this.birthDate,
    required this.pin,
  });

  @override
  List<Object> get props => [user, birthDate, pin];
}

class AuthUnlockRequested extends AuthEvent {
  final String pin;
  const AuthUnlockRequested(this.pin);
  @override
  List<Object> get props => [pin];
}

class AuthLockRequested extends AuthEvent {}

class AuthInteractionDetected extends AuthEvent {}

/// Evento para reiniciar el timer cuando se cambia el timeout en Settings
class AuthTimeoutUpdated extends AuthEvent {
  final int timeoutMinutes;
  const AuthTimeoutUpdated(this.timeoutMinutes);
  @override
  List<Object> get props => [timeoutMinutes];
}
