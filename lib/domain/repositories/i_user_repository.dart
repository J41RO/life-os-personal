import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../entities/financial_entities.dart';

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

  /// Verifica si el usuario ya tiene un PIN configurado.
  Future<bool> hasPin(String userId);

  /// Crea una nueva cuenta financiera.
  Future<Either<Failure, void>> createAccount(Account account);

  /// Obtiene el resumen financiero (Saldo Disponible, Patrimonio, Deudas).
  Future<Either<Failure, FinancialSummary>> getFinancialSummary();

  /// Crea un nuevo activo financiero.
  Future<Either<Failure, void>> createAsset(Asset asset);

  /// Obtiene la lista de todos los activos (bienes) del usuario.
  Future<Either<Failure, List<Asset>>> getAssets();

  /// Elimina un activo por su ID.
  Future<Either<Failure, void>> deleteAsset(String id);

  /// Realiza un reset de fábrica borrar DB, SecureStorage y SharedPreferences.
  Future<Either<Failure, void>> factoryReset();

  /// Pobla la base de datos con categorías por defecto si no existen.
  Future<Either<Failure, void>> seedDefaultCategories(String userId);

  /// Actualiza el saldo de una cuenta.
  Future<Either<Failure, void>> updateAccountBalance(
    String accountId,
    double newBalance,
  );
}
