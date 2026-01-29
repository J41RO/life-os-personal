part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserProfile user;

  const Authenticated(this.user);

  @override
  List<Object> get props => [user];
}

class Unauthenticated extends AuthState {}

class AuthOnboardingRequired extends AuthState {
  final UserProfile user;
  const AuthOnboardingRequired(this.user);
  @override
  List<Object> get props => [user];
}

class AuthOnboardingSuccess extends AuthState {
  final UserProfile user;
  const AuthOnboardingSuccess(this.user);
  @override
  List<Object> get props => [user];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object> get props => [message];
}

class AuthLocked extends AuthState {
  final UserProfile user;
  final int pinLength;
  const AuthLocked(this.user, {this.pinLength = 4});
  @override
  List<Object> get props => [user, pinLength];
}
