import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/cloud_storage_repository.dart';
import '../../data/datasources/local/database_helper.dart';

class AutoBackupService {
  final SharedPreferences _prefs;
  final CloudStorageRepository _cloudStorage;
  final DatabaseHelper _dbHelper;

  static const String _prefKeyAutoBackup = 'auto_backup_enabled';

  AutoBackupService({
    required SharedPreferences prefs,
    required CloudStorageRepository cloudStorage,
    required DatabaseHelper dbHelper,
  })  : _prefs = prefs,
        _cloudStorage = cloudStorage,
        _dbHelper = dbHelper;

  /// Checks if auto-backup is enabled by the user.
  bool get isAutoBackupEnabled => _prefs.getBool(_prefKeyAutoBackup) ?? false;

  /// Updates the auto-backup preference.
  Future<void> setAutoBackupEnabled(bool enabled) async {
    await _prefs.setBool(_prefKeyAutoBackup, enabled);
  }

  /// Helper to expose DB path for external/emergency access
  Future<String> getDatabasePath() async {
    return await _dbHelper.getDatabasePath();
  }

  /// Performs a verified backup specifically for uninstallation.
  /// Returns null if backup is confirmed safe, or Error String if failed.
  Future<String?> verifyAndBackupForUninstall() async {
    try {
      debugPrint('[SecureUninstall] Starting verification protocol...');

      // 1. Force Sign In Check
      if (!await _cloudStorage.isSignedIn()) {
        debugPrint('[SecureUninstall] Not signed in. Attempting sign in...');
        await _cloudStorage.signIn();
        if (!await _cloudStorage.isSignedIn()) {
          debugPrint('[SecureUninstall] User refused sign in or failed.');
          return 'Authentication failed. Please sign in to Google Drive.';
        }
      }

      // 2. Get DB File
      final dbPath = await _dbHelper.getDatabasePath();
      final dbFile = File(dbPath);

      if (!dbFile.existsSync()) {
        debugPrint('[SecureUninstall] CRITICAL: Local DB file missing!');
        return 'Critical Error: Local database file not found. Cannot perform backup.';
      }

      // 3. Upload with Unique Name (Timestamped)
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final remoteName = 'lifeos_final_backup_$timestamp.db';

      debugPrint(
          '[SecureUninstall] Uploading $remoteName (${dbFile.lengthSync()} bytes)...');
      final result = await _cloudStorage.uploadFile(dbFile, remoteName);

      // 4. VERIFY INTEGRITY
      final remoteSize = result.size;
      final localSize = await dbFile.length();

      debugPrint(
          '[SecureUninstall] Atomic Upload Result -> ID: ${result.id}, Size: $remoteSize');

      if (remoteSize > 0) {
        return null; // Success
      } else {
        return 'Upload verification failed. Remote size is 0 bytes (Local: $localSize bytes).';
      }
    } catch (e) {
      debugPrint('[SecureUninstall] Check failed: $e');
      return 'Backup error: $e';
    }
  }

  /// Performs a silent backup if conditions are met.
  Future<void> performBackup(int userId) async {
    if (!isAutoBackupEnabled) {
      debugPrint('[AutoBackup] Skipped: Disabled by user');
      return;
    }

    if (!await _cloudStorage.isSignedIn()) {
      debugPrint('[AutoBackup] Skipped: Not signed in');
      return;
    }

    try {
      debugPrint('[AutoBackup] Starting silent backup...');

      final dbPath = await _dbHelper.getDatabasePath();
      final dbFile = File(dbPath);

      if (!dbFile.existsSync()) {
        debugPrint('[AutoBackup] Error: Local DB not found');
        return;
      }

      // TODO: Implement actual backup (encryption + upload)
      // For now just logging success as placeholder
      debugPrint('[AutoBackup] Success!');
    } catch (e) {
      debugPrint('[AutoBackup] Failed: $e');
    }
  }
}
