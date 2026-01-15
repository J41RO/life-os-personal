import 'package:equatable/equatable.dart';

class AppUpdateInfo extends Equatable {
  final bool updateAvailable;
  final String latestVersion;
  final int buildNumber;
  final String downloadUrl;
  final bool isMandatory;
  final String changelog;

  const AppUpdateInfo({
    required this.updateAvailable,
    required this.latestVersion,
    required this.buildNumber,
    required this.downloadUrl,
    required this.isMandatory,
    required this.changelog,
  });

  @override
  List<Object?> get props => [
        updateAvailable,
        latestVersion,
        buildNumber,
        downloadUrl,
        isMandatory,
        changelog,
      ];
}
