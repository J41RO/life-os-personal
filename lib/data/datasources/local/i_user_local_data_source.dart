import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';

abstract class IUserLocalDataSource {
  /// Obtiene el usuario cacheado en la DB local.
  /// Throws [CacheException] si no existe.
  Future<UserProfile> getUser();

  /// Guarda o actualiza el usuario en la DB local.
  Future<void> cacheUser(UserProfile user);

  /// Obtiene el resumen financiero agregado (Cuentas + Activos - Pasivos).
  Future<FinancialSummary?> getFinancialSummary();

  /// Guarda un nuevo activo financiero.
  Future<void> saveAsset(Asset asset, String userId);

  /// Guarda una nueva cuenta financiera.
  Future<void> saveAccount(Account account, String userId);

  /// Borra todos los datos de la base de datos local.
  Future<void> deleteAllData();
}
