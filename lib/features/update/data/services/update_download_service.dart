import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class UpdateDownloadService {
  final Dio _dio;

  UpdateDownloadService({Dio? dio}) : _dio = dio ?? Dio();

  Future<File> downloadUpdate(String url,
      {Function(int, int)? onProgress, String? customPath}) async {
    try {
      final String savePath;
      if (customPath != null) {
        savePath = customPath;
      } else {
        final tempDir = await getTemporaryDirectory();
        savePath = '${tempDir.path}\\update_setup.exe';
      }

      await _dio.download(
        url,
        savePath,
        onReceiveProgress: onProgress,
      );

      return File(savePath);
    } catch (e) {
      throw Exception('Download failed: $e');
    }
  }

  Future<void> launchInstaller(File file) async {
    // Run the installer silently if possible, or just open it
    // Using Process.run to launch
    // Arguments found in typical Inno Setup: /SILENT or /VERYSILENT
    // But for safety, let's just launch it so user sees the UI.
    await Process.start(file.path, []);
    exit(0); // Close current app
  }
}
