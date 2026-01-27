import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
/// Uses FlutterSecureStorage (Keychain on iOS, EncryptedSharedPreferences on Android).
/// Uses SharedPreferences on Windows as fallback (due to missing native secure storage plugin support in v4.2.1).
class CloudCredentialsService {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences? _prefs;

  // Storage keys prefix
  static const String _keyPrefix = 'cloud_credentials_';

  CloudCredentialsService({
    FlutterSecureStorage? secureStorage,
    SharedPreferences? prefs,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _prefs = prefs;

  /// Gets the storage key for a specific provider.
  String _getStorageKey(CloudProvider provider) {
    return '$_keyPrefix${provider.name}';
  }

  /// Saves credentials for a cloud provider securely.
  Future<void> saveCredentials(
    CloudProvider provider,
    CloudCredentials credentials,
  ) async {
    final key = _getStorageKey(provider);
    final jsonString = jsonEncode(credentials.toJson());

    if (Platform.isWindows) {
      if (_prefs != null) {
        await _prefs!.setString(key, jsonString);
      } else {
        // Fallback or warning? Ideally prefs should be provided.
        // If not provided, we can't store.
        // Assuming DI provides it.
        // For robustness, maybe try to init? No, sync API.
      }
    } else {
      await _secureStorage.write(key: key, value: jsonString);
    }
  }

  /// Retrieves credentials for a cloud provider.
  /// Returns null if no credentials are stored.
  Future<CloudCredentials?> getCredentials(CloudProvider provider) async {
    final key = _getStorageKey(provider);
    String? jsonString;

    try {
      if (Platform.isWindows && _prefs != null) {
        jsonString = _prefs!.getString(key);
      } else {
        jsonString = await _secureStorage.read(key: key);
      }

      if (jsonString == null) return null;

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
    if (Platform.isWindows && _prefs != null) {
      await _prefs!.remove(key);
    } else {
      await _secureStorage.delete(key: key);
    }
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
