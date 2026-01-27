import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

class UpdateCheckerService {
  final Dio _dio;

  // GitHub Repository Info
  static const String _owner = 'J41RO';
  static const String _repo = 'life-os-personal';

  UpdateCheckerService({Dio? dio}) : _dio = dio ?? Dio();

  Future<UpdateInfo?> check({String? currentVersionStr}) async {
    try {
      // 1. Get current version
      final Version currentVersion;
      if (currentVersionStr != null) {
        currentVersion = Version.parse(currentVersionStr);
      } else {
        final packageInfo = await PackageInfo.fromPlatform();
        currentVersion = Version.parse(packageInfo.version);
      }

      // 2. Fetch latest release from GitHub
      final response = await _dio.get(
        'https://api.github.com/repos/$_owner/$_repo/releases/latest',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final tagName = data['tag_name'] as String;
        // Remove 'v' prefix if present
        final cleanTag =
            tagName.startsWith('v') ? tagName.substring(1) : tagName;
        final latestVersion = Version.parse(cleanTag);

        // 3. Compare versions
        if (latestVersion > currentVersion) {
          // Find asset
          final assets = data['assets'] as List;
          final asset = assets.firstWhere(
            (a) =>
                (a['name'] as String).endsWith('.exe') ||
                (a['name'] as String).endsWith('.zip'),
            orElse: () => null,
          );

          if (asset != null) {
            return UpdateInfo(
              version: latestVersion.toString(),
              downloadUrl: asset['browser_download_url'],
              releaseNotes: data['body'] ?? '',
            );
          }
        }
      }
    } catch (e) {
      // Fail silently or log
      print('Update check failed: $e');
    }
    return null;
  }
}

class UpdateInfo {
  final String version;
  final String downloadUrl;
  final String releaseNotes;

  UpdateInfo({
    required this.version,
    required this.downloadUrl,
    required this.releaseNotes,
  });
}
