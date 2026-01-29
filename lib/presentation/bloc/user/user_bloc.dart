import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/user/get_current_user_usecase.dart';
import '../../../domain/usecases/user/create_user_usecase.dart';
import '../../../domain/usecases/user/update_user_profile_usecase.dart';
import '../../../domain/usecases/user/generate_user_identity_usecase.dart';
import 'user_event.dart';
import 'user_state.dart';
import '../../../../core/services/google_auth_service.dart';

/// Bloc for managing user state
class UserBloc extends Bloc<UserEvent, UserState> {
  /// Use cases
  final GetCurrentUserUseCase getCurrentUser;

  /// Create user use case
  final CreateUserUseCase createUser;

  /// Update user profile use case
  final UpdateUserProfileUseCase updateUserProfile;

  /// Generate user identity use case
  final GenerateUserIdentityUseCase generateUserIdentity;

  /// Google Auth Service
  final GoogleAuthService googleAuthService;

  /// Constructor
  UserBloc({
    required this.getCurrentUser,
    required this.createUser,
    required this.updateUserProfile,
    required this.generateUserIdentity,
    required this.googleAuthService,
  }) : super(const UserInitial()) {
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<CreateUserEvent>(_onCreateUser);
    on<UpdateUserProfileEvent>(_onUpdateUserProfile);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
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
      (user) async {
        // Asegurar Identidad Dual (UUID)
        final identityResult = await generateUserIdentity(user);
        identityResult.fold(
          (failure) => emit(UserError(
              'Error generando identidad: ${failure.message}')), // Fatal?
          (updatedUser) => emit(UserLoaded(updatedUser)),
        );
      },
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
      (user) async {
        // Generar identidad para nuevo usuario
        final identityResult = await generateUserIdentity(user);
        identityResult.fold(
          (failure) => emit(UserError(failure.message)),
          (updatedUser) => emit(UserCreated(updatedUser)),
        );
      },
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

  Future<void> _onSignInWithGoogle(
    SignInWithGoogleEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());
    try {
      final googleUser = await googleAuthService.signIn();
      if (googleUser == null) {
        // Sign in cancelled by user
        emit(const UserEmpty());
        return;
      }

      // Auto-create user from Google data if not exists
      // Check if user exists locally first (not implemented fully here, assuming flow)

      // For MVP: Convert Google User to Local User
      // Note: In a real app we would check if this email already exists in our DB

      final result = await createUser(
        fullName: googleUser.displayName ?? 'Usuario Google',
        birthDate: DateTime(
            2000, 1, 1), // Default because Google doesn't share DOB easily
        country: 'Estados Unidos', // Default or guess from Locale
        currency: 'USD',
      );

      result.fold(
        (failure) => emit(
            UserError('Error al crear perfil con Google: ${failure.message}')),
        (user) => emit(UserCreated(user)),
      );
    } catch (e) {
      emit(UserError('Error Google Sign-In: $e'));
    }
  }
}
