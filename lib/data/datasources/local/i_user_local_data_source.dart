import 'package:life_os_finance/domain/entities/user_profile.dart';

abstract class IUserLocalDataSource {
  /// Obtiene el usuario cacheado en la DB local.
  /// Throws [CacheException] si no existe.
  Future<UserProfile> getUser();

  /// Guarda o actualiza el usuario en la DB local.
  Future<void> cacheUser(UserProfile user);
}
