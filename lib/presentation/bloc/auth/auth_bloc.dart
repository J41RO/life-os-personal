import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/domain/repositories/i_user_repository.dart';

import 'dart:async';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final IUserRepository repository;
  Timer? _autoLockTimer;

  AuthBloc({required this.repository}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthOnboardingCompleted>(_onAuthOnboardingCompleted);
    on<AuthUnlockRequested>(_onAuthUnlockRequested);
    on<AuthLockRequested>(_onAuthLockRequested);
    on<AuthInteractionDetected>((event, emit) => _resetAutoLockTimer());
    on<AuthTimeoutUpdated>(
      (event, emit) => _resetAutoLockTimer(event.timeoutMinutes),
    );
  }

  @override
  Future<void> close() {
    _autoLockTimer?.cancel();
    return super.close();
  }

  Future<void> _resetAutoLockTimer([int? newTimeout]) async {
    _autoLockTimer?.cancel();
    final timeoutMinutes =
        newTimeout ?? await repository.getInactivityTimeout();
    if (isClosed) return;
    if (timeoutMinutes > 0) {
      _autoLockTimer = Timer(Duration(minutes: timeoutMinutes), () {
        add(AuthLockRequested());
      });
    }
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await repository.getUser();
    await result.fold((failure) async => emit(Unauthenticated()), (user) async {
      // Seed default categories for existing user session
      await repository.seedDefaultCategories(user.id);

      // Directamente chequeamos si necesita PIN, sin importar birthDate
      if (await repository.hasPin(user.id)) {
        final pinLength = await repository.getPinLength(user.id);
        emit(AuthLocked(user, pinLength: pinLength));
      } else {
        emit(AuthOnboardingRequired(user));
      }
    });
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await repository.signInAndRegisterFounder();
    await result.fold(
      (failure) async =>
          emit(const AuthError('Error al iniciar sesión con Google')),
      (user) async {
        // Seed default categories for new/logged-in user
        await repository.seedDefaultCategories(user.id);

        // Directamente chequeamos si necesita PIN
        if (await repository.hasPin(user.id)) {
          final pinLength = await repository.getPinLength(user.id);
          emit(AuthLocked(user, pinLength: pinLength));
        } else {
          emit(AuthOnboardingRequired(user));
        }
      },
    );
  }

  Future<void> _onAuthOnboardingCompleted(
    AuthOnboardingCompleted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    // Solo guardamos el PIN, ignorando birthDate
    final result = await repository.saveUserOnboardingData(
      user: event.user,
      birthDate: DateTime(
        2000,
      ), // Dummy date for now, as it's required by repo signature
      pin: event.pin,
    );
    await result.fold(
      (failure) async => emit(const AuthError('Error guardando datos')),
      (_) async {
        // Seed categories after onboarding completion
        await repository.seedDefaultCategories(event.user.id);

        final updatedUser = UserProfile(
          id: event.user.id,
          googleId: event.user.googleId,
          name: event.user.name,
          email: event.user.email,
          currency: event.user.currency,
          privacyLevel: event.user.privacyLevel,
          isFounder: event.user.isFounder,
          birthDate: null, // No longer tracking here
        );
        emit(AuthOnboardingSuccess(updatedUser));
      },
    );
  }

  Future<void> _onAuthUnlockRequested(
    AuthUnlockRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is AuthLocked) {
      final verifyResult = await repository.verifyPin(
        currentState.user.id,
        event.pin,
      );
      await verifyResult.fold(
        (failure) async => emit(const AuthError('Error al verificar PIN')),
        (isValid) async {
          if (isValid) {
            emit(Authenticated(currentState.user));
            await _resetAutoLockTimer();
          } else {
            emit(const AuthError('PIN incorrecto'));
            // Re-emit Locked after error to allow retry
            emit(
              AuthLocked(currentState.user, pinLength: currentState.pinLength),
            );
          }
        },
      );
    }
  }

  Future<void> _onAuthLockRequested(
    AuthLockRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is Authenticated) {
      _autoLockTimer?.cancel();
      final pinLength = await repository.getPinLength(currentState.user.id);
      emit(AuthLocked(currentState.user, pinLength: pinLength));
    }
  }
}
