import 'package:equatable/equatable.dart';
import '../../../domain/entities/user_entity.dart';

/// Base class for User state
abstract class UserState extends Equatable {
  /// Constructor
  const UserState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class UserInitial extends UserState {
  /// Constructor
  const UserInitial();
}

/// Loading state
class UserLoading extends UserState {
  /// Constructor
  const UserLoading();
}

/// State when user is loaded
class UserLoaded extends UserState {
  /// Loaded user
  final UserEntity user;

  /// Constructor
  const UserLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

/// State when no user exists
class UserEmpty extends UserState {
  /// Constructor
  const UserEmpty();
}

/// Error state
class UserError extends UserState {
  /// Error message
  final String message;

  /// Constructor
  const UserError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when user is created
class UserCreated extends UserState {
  /// Created user
  final UserEntity user;

  /// Constructor
  const UserCreated(this.user);

  @override
  List<Object?> get props => [user];
}

/// State when profile is updated
class UserProfileUpdated extends UserState {
  /// Updated user
  final UserEntity user;

  /// Constructor
  const UserProfileUpdated(this.user);

  @override
  List<Object?> get props => [user];
}
