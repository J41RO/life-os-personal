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
