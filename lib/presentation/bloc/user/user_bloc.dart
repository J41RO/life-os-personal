import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/user/get_current_user_usecase.dart';
import '../../../domain/usecases/user/create_user_usecase.dart';
import '../../../domain/usecases/user/update_user_profile_usecase.dart';
import 'user_event.dart';
import 'user_state.dart';

/// Bloc for managing user state
class UserBloc extends Bloc<UserEvent, UserState> {
  /// Use cases
  final GetCurrentUserUseCase getCurrentUser;

  /// Create user use case
  final CreateUserUseCase createUser;

  /// Update user profile use case
  final UpdateUserProfileUseCase updateUserProfile;

  /// Constructor
  UserBloc({
    required this.getCurrentUser,
    required this.createUser,
    required this.updateUserProfile,
  }) : super(const UserInitial()) {
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<CreateUserEvent>(_onCreateUser);
    on<UpdateUserProfileEvent>(_onUpdateUserProfile);
  }

  Future<void> _onGetCurrentUser(
    GetCurrentUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());

    final result = await getCurrentUser();

    result.fold(
      (failure) {
        // Si no hay usuario, emitir UserEmpty
        if (failure.message.contains('No user found')) {
          emit(const UserEmpty());
        } else {
          emit(UserError(failure.message));
        }
      },
      (user) => emit(UserLoaded(user)),
    );
  }

  Future<void> _onCreateUser(
    CreateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());

    final result = await createUser(
      fullName: event.fullName,
      birthDate: event.birthDate,
      country: event.country,
      currency: event.currency,
    );

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) => emit(UserCreated(user)),
    );
  }

  Future<void> _onUpdateUserProfile(
    UpdateUserProfileEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());

    final result = await updateUserProfile(
      userId: event.userId,
      fullName: event.fullName,
      birthDate: event.birthDate,
      country: event.country,
      currency: event.currency,
      isBudgetAlertsEnabled: event.isBudgetAlertsEnabled,
    );

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) => emit(UserProfileUpdated(user)),
    );
  }
}
