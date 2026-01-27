import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'auto_backup_service.dart';

class UninstallService {
  final AutoBackupService _backupService;

  UninstallService({required AutoBackupService backupService})
      : _backupService = backupService;

  /// Main entry point for the self-destruct sequence.
  /// 1. Verifies Cloud Backup.
  /// 2. If valid, triggers native uninstaller.
  /// The string returned is the ERROR message. Null means success (and app exit).
  Future<String?> initiateSelfDestruct() async {
    debugPrint('[UninstallService] Initiating Self-Destruct Sequence...');

    // PHASE 1: Cloud Insurance
    final backupError = await _backupService.verifyAndBackupForUninstall();
    if (backupError != null) {
      debugPrint(
          '[UninstallService] Aborting: Cloud Backup Failed ($backupError).');
      return backupError;
    }

    // PHASE 2: Execute Uninstaller
    final success = await _executeNativeUninstaller();
    return success ? null : 'Could not locate or launch unins000.exe';
  }

  Future<bool> _executeNativeUninstaller() async {
    try {
      // 1. Locate unins000.exe
      // Platform.resolvedExecutable gives "C:\...\personal_finance.exe"
      final appDir = path.dirname(Platform.resolvedExecutable);
      final uninstallerPath = path.join(appDir, 'unins000.exe');

      final uninstaller = File(uninstallerPath);
      if (!await uninstaller.exists()) {
        debugPrint(
            '[UninstallService] Error: unins000.exe not found at $uninstallerPath');
        return false;
      }

      debugPrint('[UninstallService] Found uninstaller: $uninstallerPath');

      // 2. Execute it
      // We use Process.start safely.
      // /SILENT or /VERYSILENT could be used, but user might want to see it cleaning up.
      // Usually, the uninstaller requires the app to be closed.
      // Inno Setup uninstaller automatically attempts to close the app if configured,
      // or we can close ourselves immediately after spawning the process.

      // We pass the flag to NOT suppress messages entirely so user sees "Goodbye"?
      // Or maybe just /SILENT to make it quick.
      // Let's rely on standard UI (no flags) first to ensure user confirms the specific Inno dialogs?
      // "Are you sure you want to remove..."
      // But we just did the "Are you sure" in our UI. So /SILENT is better.

      await Process.start(
        uninstallerPath,
        ['/SILENT'],
        mode: ProcessStartMode.detached, // Run independent of this app
      );

      // 3. Kill Self
      exit(0);

      // Unreachable, but for linting
      return true;
    } catch (e) {
      debugPrint('[UninstallService] Execution failed: $e');
      return false;
    }
  }
}
