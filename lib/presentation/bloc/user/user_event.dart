import 'package:equatable/equatable.dart';

/// Base class for User events
abstract class UserEvent extends Equatable {
  /// Constructor
  const UserEvent();

  @override
  List<Object?> get props => [];
}

/// Event to get current user
class GetCurrentUserEvent extends UserEvent {
  /// Constructor
  const GetCurrentUserEvent();
}

/// Event for creating a user
class CreateUserEvent extends UserEvent {
  /// Full name of the user
  final String fullName;

  /// Birth date of the user
  final DateTime birthDate;

  /// Country of the user
  final String country;

  /// Currency of the user
  final String currency;

  /// Constructor
  const CreateUserEvent({
    required this.fullName,
    required this.birthDate,
    required this.country,
    required this.currency,
  });

  @override
  List<Object?> get props => [fullName, birthDate, country, currency];
}

/// Event to update user profile
class UpdateUserProfileEvent extends UserEvent {
  /// User ID
  final int userId;

  /// Updated full name
  final String? fullName;

  /// Updated birth date
  final DateTime? birthDate;

  /// Updated country
  final String? country;

  /// Updated currency
  final String? currency;

  /// Updated budget alerts preference
  final bool? isBudgetAlertsEnabled;

  /// Constructor
  const UpdateUserProfileEvent({
    required this.userId,
    this.fullName,
    this.birthDate,
    this.country,
    this.currency,
    this.isBudgetAlertsEnabled,
  });

  @override
  List<Object?> get props =>
      [userId, fullName, birthDate, country, currency, isBudgetAlertsEnabled];
}

/// Event for signing in with Google
class SignInWithGoogleEvent extends UserEvent {
  /// Constructor
  const SignInWithGoogleEvent();
}
