import '../../domain/entities/app_update_info.dart';

class AppUpdateInfoModel extends AppUpdateInfo {
  const AppUpdateInfoModel({
    required super.updateAvailable,
    required super.latestVersion,
    required super.buildNumber,
    required super.downloadUrl,
    required super.isMandatory,
    required super.changelog,
  });

  factory AppUpdateInfoModel.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfoModel(
      updateAvailable: json['update_available'] ?? false,
      latestVersion: json['latest_version'] ?? '',
      buildNumber: json['build_number'] ?? 0,
      downloadUrl: json['download_url'] ?? '',
      isMandatory: json['is_mandatory'] ?? false,
      changelog: json['changelog'] ?? '',
    );
  }
}
