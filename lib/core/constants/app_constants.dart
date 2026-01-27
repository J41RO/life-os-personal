/// Constantes globales de la aplicación
class AppConstants {
  /// Nombre de la aplicación
  static const String appName = 'MisFinanzas Personal';

  /// Versión actual de la aplicación
  static const String appVersion = '1.0.0';

  // Base de datos

  /// Nombre del archivo de base de datos
  static const String dbName = 'personal_finance.db';

  /// Versión de la base de datos
  static const int dbVersion = 17;

  /// Carpeta donde se almacenan las bases de datos
  static const String dbFolder = 'databases';

  // Almacenamiento

  /// Carpeta para backups
  static const String backupFolder = 'backups';

  // SharedPreferences Keys

  /// Key para el modo oscuro/claro
  static const String keyThemeMode = 'theme_mode';

  /// Key para indicar si el onboarding fue completado
  static const String keyOnboardingCompleted = 'onboarding_completed';

  /// Key para la fecha de la última sincronización
  static const String keyLastSync = 'last_sync';

  // Constructor privado para prevenir instanciación
  AppConstants._();
}
