import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/user_profile.dart';

abstract class IUserRepository {
  /// Obtiene el perfil del usuario actual.
  /// Retorna [Failure] si hay error o [UserProfile] si es exitoso.
  Future<Either<Failure, UserProfile>> getUser();

  /// Guarda o actualiza el usuario en la DB local.
  Future<Either<Failure, void>> saveUser(UserProfile user);

  /// Inicia sesión con Google, obtiene ID de máquina y valida Founder.
  Future<Either<Failure, UserProfile>> signInAndRegisterFounder();

  /// Guarda datos de onboarding (Fecha Nacimiento y PIN).
  Future<Either<Failure, void>> saveUserOnboardingData({
    required UserProfile user,
    required DateTime birthDate,
    required String pin,
  });

  Future<Either<Failure, bool>> verifyPin(String userId, String pin);
  Future<int> getInactivityTimeout();
  Future<void> setInactivityTimeout(int minutes);
  Future<int> getPinLength(String userId);
}
