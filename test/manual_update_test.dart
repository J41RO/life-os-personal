import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/features/update/data/services/update_checker_service.dart';
import 'package:personal_finance/features/update/data/services/update_download_service.dart';
import 'package:dio/dio.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test('Integration: Check for updates and download', skip: true, () async {
    final dio = Dio();
    final checker = UpdateCheckerService(dio: dio);

    debugPrint('Checking for updates...');
    final info = await checker.check();

    if (info != null) {
      debugPrint('✅ Update Found!');
      debugPrint('Version: ${info.version}');
      debugPrint('URL: ${info.downloadUrl}');
      debugPrint('Notes loaded: ${info.releaseNotes.isNotEmpty}');

      expect(info.version, '1.0.5');
      expect(info.downloadUrl, contains('personal_finance'));

      // Test Download
      debugPrint('Downloading file...');
      final downloader = UpdateDownloadService(dio: dio);
      final file = await downloader.downloadUpdate(info.downloadUrl,
          customPath: 'update_test.exe',
          onProgress: (c, t) =>
              debugPrint('Progress: ${(c / t * 100).toStringAsFixed(1)}%'));

      debugPrint('✅ Downloaded to: ${file.path}');
      expect(file.existsSync(), true);

      // Cleanup
      try {
        file.deleteSync();
      } catch (_) {}
    } else {
      debugPrint(
          '❌ No update found. Ensure pubspec version < 1.0.5 and GitHub release exists.');
      fail('Update should be found');
    }
  });
}
