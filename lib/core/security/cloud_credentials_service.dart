import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/security/encryption_service.dart';

/// Enumeration of supported cloud storage providers.
enum CloudProvider {
  googleDrive,
  oneDrive,
  mega,
  dropbox,
}

/// Model to store OAuth credentials for a cloud provider.
class CloudCredentials {
  final String? accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;
  final String? userEmail;

  CloudCredentials({
    this.accessToken,
    this.refreshToken,
    this.expiresAt,
    this.userEmail,
  });

  bool get isExpired {
    if (expiresAt == null) return true;
    return DateTime.now().isAfter(expiresAt!);
  }

  bool get isValid => accessToken != null && !isExpired;

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt?.toIso8601String(),
        'userEmail': userEmail,
      };

  factory CloudCredentials.fromJson(Map<String, dynamic> json) {
    return CloudCredentials(
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      userEmail: json['userEmail'] as String?,
    );
  }
}

/// Service to securely store and retrieve cloud provider credentials.
/// Now uses AES-256 via EncryptionService.
class CloudCredentialsService {
  final SharedPreferences _prefs;
  final EncryptionService _encryptionService;

  // Storage keys prefix
  static const String _keyPrefix = 'cloud_credentials_';

  CloudCredentialsService({
    required SharedPreferences prefs,
    required EncryptionService encryptionService,
  })  : _prefs = prefs,
        _encryptionService = encryptionService;

  /// Gets the storage key for a specific provider.
  String _getStorageKey(CloudProvider provider) {
    return '$_keyPrefix${provider.name}';
  }

  /// Saves credentials for a cloud provider.
  Future<void> saveCredentials(
    CloudProvider provider,
    CloudCredentials credentials,
  ) async {
    final key = _getStorageKey(provider);
    final jsonString = jsonEncode(credentials.toJson());

    // Encrypt using AES Master Key
    await _encryptionService.init(); // Ensure key is loaded
    final encrypted = _encryptionService.encrypt(jsonString);

    await _prefs.setString(key, encrypted);
  }

  /// Retrieves credentials for a cloud provider.
  /// Returns null if no credentials are stored.
  /// Automatically migrates Base64 -> AES if needed.
  Future<CloudCredentials?> getCredentials(CloudProvider provider) async {
    final key = _getStorageKey(provider);
    final storedValue = _prefs.getString(key);

    if (storedValue == null) return null;

    try {
      await _encryptionService.init();
      String jsonString;

      if (storedValue.contains(':')) {
        // AES format
        jsonString = _encryptionService.decrypt(storedValue);
      } else {
        // Legacy Base64 format -> MIGRATE
        jsonString = utf8.decode(base64.decode(storedValue));

        // Re-save as AES immediately (Self-Healing)
        final encrypted = _encryptionService.encrypt(jsonString);
        await _prefs.setString(key, encrypted);
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return CloudCredentials.fromJson(json);
    } catch (_) {
      // Corrupted data, delete it
      await deleteCredentials(provider);
      return null;
    }
  }

  /// Deletes credentials for a cloud provider.
  Future<void> deleteCredentials(CloudProvider provider) async {
    final key = _getStorageKey(provider);
    await _prefs.remove(key);
  }

  /// Checks if credentials exist and are valid for a provider.
  Future<bool> hasValidCredentials(CloudProvider provider) async {
    final credentials = await getCredentials(provider);
    return credentials?.isValid ?? false;
  }

  /// Gets the user email for a connected provider.
  Future<String?> getUserEmail(CloudProvider provider) async {
    final credentials = await getCredentials(provider);
    return credentials?.userEmail;
  }

  /// Gets list of all connected providers.
  Future<List<CloudProvider>> getConnectedProviders() async {
    final connected = <CloudProvider>[];

    for (final provider in CloudProvider.values) {
      if (await hasValidCredentials(provider)) {
        connected.add(provider);
      }
    }

    return connected;
  }

  /// Clears all stored credentials (useful for logout).
  Future<void> clearAll() async {
    for (final provider in CloudProvider.values) {
      await deleteCredentials(provider);
    }
  }

  /// Updates only the access token (for token refresh).
  Future<void> updateAccessToken(
    CloudProvider provider,
    String newAccessToken,
    DateTime expiresAt,
  ) async {
    final existing = await getCredentials(provider);
    if (existing == null) return;

    final updated = CloudCredentials(
      accessToken: newAccessToken,
      refreshToken: existing.refreshToken,
      expiresAt: expiresAt,
      userEmail: existing.userEmail,
    );

    await saveCredentials(provider, updated);
  }
}
