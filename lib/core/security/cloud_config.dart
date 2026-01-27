/// Configuration for cloud service API credentials.
/// These are the OAuth Client IDs/Secrets for each provider.
///
/// SECURITY NOTE:
/// - In production, these should be stored in a .env file or fetched from a secure backend.
/// - For desktop apps, client secrets are less sensitive (public clients) but still should
///   not be committed to public repositories.
/// - Consider using dart-define or environment variables for production builds.
abstract class CloudConfig {
  // --- Google Drive ---
  // Create at: https://console.cloud.google.com/apis/credentials
  // Type: Desktop Application
  static const String googleClientId = String.fromEnvironment(
      'GOOGLE_CLIENT_ID',
      defaultValue:
          '122286459611-jpj6uagb01dcajucie6e61d1vbtrupic.apps.googleusercontent.com'); // Replace or use --dart-define
  static const String googleClientSecret = String.fromEnvironment(
      'GOOGLE_CLIENT_SECRET',
      defaultValue:
          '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'); // Replace or use --dart-define

  static const List<String> googleScopes = [
    'https://www.googleapis.com/auth/drive.file',
    'https://www.googleapis.com/auth/drive.appdata',
    'https://www.googleapis.com/auth/userinfo.email',
  ];

  // --- OneDrive (Microsoft Graph) ---
  // Create at: https://portal.azure.com/#view/Microsoft_AAD_RegisteredApps
  // Type: Mobile and desktop applications
  static const String oneDriveClientId = ''; // TODO: Add your Azure App ID
  static const String oneDriveTenantId =
      'common'; // 'common' for personal + work accounts

  static const List<String> oneDriveScopes = [
    'Files.ReadWrite',
    'Files.ReadWrite.AppFolder',
    'offline_access',
    'User.Read',
  ];

  // --- Dropbox ---
  // Create at: https://www.dropbox.com/developers/apps
  // Type: Scoped Access, Full Dropbox or App Folder
  static const String dropboxAppKey = ''; // TODO: Add your Dropbox App Key
  static const String dropboxAppSecret =
      ''; // TODO: Add your Dropbox App Secret

  // --- MEGA ---
  // MEGA uses email/password authentication, not OAuth
  // No client ID needed, but we store the app identifier
  static const String megaAppName = 'LifeOS_Finance';

  // --- App Folder Names (where backups are stored) ---
  static const String appFolderName = 'LifeOS_Backups';
  static const String backupFileName = 'finance_backup.db.aes';

  // --- Sync Settings ---
  static const Duration tokenRefreshBuffer = Duration(minutes: 5);
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
}
