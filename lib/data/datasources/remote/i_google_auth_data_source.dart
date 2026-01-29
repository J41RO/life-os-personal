import 'package:life_os_finance/domain/entities/user_profile.dart';

abstract class IGoogleAuthDataSource {
  /// Inicia el flujo de Google Sign-In.
  /// Retorna un Partial Profile (solo id, email, name, photo).
  /// Lanza [AuthException] si falla.
  Future<UserProfile> signIn();

  /// Cierra la sesión de Google.
  Future<void> signOut();

  /// Retorna el token de acceso actual si existe.
  Future<String?> getAccessToken();
}
