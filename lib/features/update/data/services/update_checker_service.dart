import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/config/api_config.dart';

class UpdateCheckerService {
  final Dio _dio;

  UpdateCheckerService({Dio? dio}) : _dio = dio ?? Dio();

  Future<UpdateInfo?> check() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final response = await _dio.get(
        '${ApiConfig.baseUrl}/api/${ApiConfig.apiVersion}/updates/check',
        queryParameters: {
          'current_version': currentVersion,
          'platform': 'windows',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['update_available'] == true) {
          return UpdateInfo(
            version: data['latest_version'],
            downloadUrl: data['download_url'],
            releaseNotes: data['changelog'] ?? '',
            isMandatory: data['is_mandatory'] ?? false,
            buildNumber: data['build_number'] ?? 0,
          );
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error checking for updates: $e');
      return null;
    }
  }
}

class UpdateInfo {
  final String version;
  final String downloadUrl;
  final String releaseNotes;
  final bool isMandatory;
  final int buildNumber;

  UpdateInfo({
    required this.version,
    required this.downloadUrl,
    required this.releaseNotes,
    this.isMandatory = false,
    this.buildNumber = 0,
  });

  bool get updateAvailable =>
      true; // Constant because we only return info if available
}
