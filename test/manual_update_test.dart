import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/features/update/data/services/update_checker_service.dart';
import 'package:personal_finance/features/update/data/services/update_download_service.dart';
import 'package:dio/dio.dart';
import 'dart:io';

void main() {
  test('Integration: Check for updates and download', () async {
    final dio = Dio();
    final checker = UpdateCheckerService(dio: dio);

    print('Checking for updates...');
    final info = await checker.check(currentVersionStr: '1.0.0');

    if (info != null) {
      print('✅ Update Found!');
      print('Version: ${info.version}');
      print('URL: ${info.downloadUrl}');
      print('Notes loaded: ${info.releaseNotes.isNotEmpty}');

      expect(info.version, '1.0.5');
      expect(info.downloadUrl, contains('personal_finance'));

      // Test Download
      print('Downloading file...');
      final downloader = UpdateDownloadService(dio: dio);
      final file = await downloader.downloadUpdate(info.downloadUrl,
          customPath: 'update_test.exe',
          onProgress: (c, t) =>
              print('Progress: ${(c / t * 100).toStringAsFixed(1)}%'));

      print('✅ Downloaded to: ${file.path}');
      expect(file.existsSync(), true);

      // Cleanup
      try {
        file.deleteSync();
      } catch (_) {}
    } else {
      print(
          '❌ No update found. Ensure pubspec version < 1.0.5 and GitHub release exists.');
      fail('Update should be found');
    }
  });
}
