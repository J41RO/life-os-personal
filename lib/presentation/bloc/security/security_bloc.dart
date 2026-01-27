import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/security_repository.dart';
import 'security_event.dart';
import 'security_state.dart';

class SecurityBloc extends Bloc<SecurityEvent, SecurityState> {
  final SecurityRepository securityRepository;

  SecurityBloc({required this.securityRepository}) : super(SecurityInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<SetPin>(_onSetPin);
    on<VerifyPin>(_onVerifyPin);
    on<AuthenticateBiometrics>(_onAuthenticateBiometrics);
    on<LogOut>(_onLogOut);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<SecurityState> emit,
  ) async {
    emit(SecurityLoading());
    final result = await securityRepository.isPinSet();

    result.fold(
      (failure) {
        emit(const SecurityError('Error checking security status'));
      },
      (isSet) {
        if (isSet) {
          emit(const SecurityLocked());
          // Auto-trigger biometrics if available/desired could be here,
          // but for now let's let the UI request it or the user tap "Biometric".
          // add(const AuthenticateBiometrics());
        } else {
          emit(SecurityUnauthenticated());
        }
      },
    );
  }

  Future<void> _onSetPin(
    SetPin event,
    Emitter<SecurityState> emit,
  ) async {
    emit(SecurityLoading());
    final result = await securityRepository.setPin(event.pin);

    result.fold(
      (failure) => emit(const SecurityError('Failed to set PIN')),
      (_) => emit(SecurityAuthenticated()),
    );
  }

  Future<void> _onVerifyPin(
    VerifyPin event,
    Emitter<SecurityState> emit,
  ) async {
    // Keep loading state minimal or visual only if needed.
    // For a cleaner UX, we might stay in Locked but just emit error if fails.

    final result = await securityRepository.verifyPin(event.pin);

    result.fold(
      (failure) => emit(const SecurityError('Error verifying PIN')),
      (isValid) {
        if (isValid) {
          emit(SecurityAuthenticated());
        } else {
          // Re-emit locked state with error flag to trigger shake animation
          emit(const SecurityLocked(isPinError: true));
          // Reset error flag after short delay so it can shake again?
          // Or UI handles "shake only on transition to true".
        }
      },
    );
  }

  Future<void> _onAuthenticateBiometrics(
    AuthenticateBiometrics event,
    Emitter<SecurityState> emit,
  ) async {
    final result = await securityRepository.authenticateWithBiometrics();

    result.fold(
      (failure) =>
          emit(const SecurityLocked(isPinError: false)), // Just stay locked
      (isAuthenticated) {
        if (isAuthenticated) {
          emit(SecurityAuthenticated());
        } else {
          emit(const SecurityLocked(isPinError: false));
        }
      },
    );
  }

  void _onLogOut(LogOut event, Emitter<SecurityState> emit) {
    emit(const SecurityLocked());
  }
}
