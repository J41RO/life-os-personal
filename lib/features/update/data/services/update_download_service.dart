import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateDownloadService {
  final Dio _dio;

  UpdateDownloadService({Dio? dio}) : _dio = dio ?? Dio();

  Future<File> downloadUpdate(String url,
      {Function(int, int)? onProgress, String? customPath}) async {
    try {
      final String savePath;
      final extension = url.toLowerCase().endsWith('.zip') ? '.zip' : '.exe';

      if (customPath != null) {
        savePath = customPath;
      } else {
        final tempDir =
            await getDownloadsDirectory() ?? await getTemporaryDirectory();
        savePath = '${tempDir.path}\\Life_OS_Update_$extension';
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
    final path = file.path.toLowerCase();

    if (path.endsWith('.exe')) {
      await Process.start(file.path, []);
      exit(0);
    } else {
      // Para ZIPs, abrimos la carpeta para que el usuario lo vea
      final Uri uri = Uri.file(file.parent.path);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
  }

  Future<void> launchUrlUri(Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
