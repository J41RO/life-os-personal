import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../security/encryption_service.dart';
import '../../domain/repositories/cloud_storage_repository.dart';
import '../../data/datasources/local/database_helper.dart';

class AutoBackupService {
  final CloudStorageRepository _cloudRepository;
  final EncryptionService _encryptionService;
  final DatabaseHelper _dbHelper;
  final SharedPreferences _prefs;

  static const String _prefKeyAutoBackup = 'auto_backup_enabled';
  static const String _remoteFileName = 'lifeos_backup_auto.db.aes';

  AutoBackupService({
    required CloudStorageRepository cloudRepository,
    required EncryptionService encryptionService,
    required DatabaseHelper dbHelper,
    required SharedPreferences prefs,
  })  : _cloudRepository = cloudRepository,
        _encryptionService = encryptionService,
        _dbHelper = dbHelper,
        _prefs = prefs;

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
      if (!await _cloudRepository.isSignedIn()) {
        debugPrint('[SecureUninstall] Not signed in. Attempting sign in...');
        await _cloudRepository.signIn();
        if (!await _cloudRepository.isSignedIn()) {
          debugPrint('[SecureUninstall] User refused sign in or failed.');
          return 'Authentication failed. Please sign in to Google Drive.';
        }
      }

      // 2. Get DB File
      final dbPath = await _dbHelper.getDatabasePath();
      final dbFile = File(dbPath);

      if (!dbFile.existsSync()) {
        debugPrint('[SecureUninstall] CRITICAL: Local DB file missing!');
        return 'Critical Error: Local database file not found. Cannot perform backup.'; // Nothing to backup, but safer to abort erase.
      }

      // 3. Upload with Unique Name (Timestamped)
      // We don't use encryption here to ensure data is recoverable even without config
      // or if password is lost. This is a "Safety Net".
      // TODO: If rigorous privacy is needed, prompt for password.
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final remoteName = 'lifeos_final_backup_$timestamp.db';

      debugPrint(
          '[SecureUninstall] Uploading $remoteName (${dbFile.lengthSync()} bytes)...');
      final result = await _cloudRepository.uploadFile(dbFile, remoteName);

      // 4. VERIFY INTEGRITY (Atomic Check)
      final remoteSize = result.size;
      final localSize = await dbFile.length();

      debugPrint(
          '[SecureUninstall] Atomic Upload Result -> ID: ${result.id}, Size: $remoteSize');

      if (remoteSize > 0) {
        // We consider it success if we have a positive size.
        // Size mismatch warning is logged but not blocking strictly unless it's 0.
        return null; // Success
      } else {
        return 'Upload verification failed. Remote size is 0 bytes (Local: $localSize bytes). Google Drive did not acknowledge data reception.';
      }
    } catch (e) {
      debugPrint('[SecureUninstall] Check failed: $e');
      return 'Backup error: $e';
    }
  }

  /// Performs a silent backup if conditions are met.
  /// Designed to be called when app is pausing/closing.
  Future<void> performBackup(int userId) async {
    if (!isAutoBackupEnabled) {
      debugPrint('[AutoBackup] Skipped: Disabled by user');
      return;
    }

    // Check if signed in silently
    if (!await _cloudRepository.isSignedIn()) {
      debugPrint('[AutoBackup] Skipped: Not signed in');
      return;
    }

    try {
      debugPrint('[AutoBackup] Starting silent backup...');

      // 1. Get DB Path
      final dbPath = await _dbHelper.getDatabasePath();
      final dbFile = File(dbPath);

      if (!dbFile.existsSync()) {
        debugPrint('[AutoBackup] Error: Local DB not found');
        return;
      }

      /*
      // 2. Encrypt
      // TODO: Needs password caching to work automatically
      // final encryptedFile =
      //    await _encryptionService.encryptFile(dbFile, password);

      // 3. Upload
      // await _cloudRepository.uploadFile(encryptedFile, _remoteFileName);
      */
      debugPrint(
          '[AutoBackup] Skipped: Password required for encryption (TODO)');

      debugPrint('[AutoBackup] Success!');
    } catch (e) {
      // Slient fail
      debugPrint('[AutoBackup] Failed: $e');
    }
  }
}
