import 'package:equatable/equatable.dart';

abstract class SecurityState extends Equatable {
  const SecurityState();

  @override
  List<Object?> get props => [];
}

class SecurityInitial extends SecurityState {}

class SecurityLoading extends SecurityState {}

/// User does not have a PIN set yet.
class SecurityUnauthenticated extends SecurityState {}

/// User has a PIN set but is currently locked.
class SecurityLocked extends SecurityState {
  final bool isPinError;

  const SecurityLocked({this.isPinError = false});

  @override
  List<Object> get props => [isPinError];
}

/// User has successfully authenticated.
class SecurityAuthenticated extends SecurityState {}

class SecurityError extends SecurityState {
  final String message;

  const SecurityError(this.message);

  @override
  List<Object> get props => [message];
}
