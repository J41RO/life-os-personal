import 'package:equatable/equatable.dart';

class UpdateRelease extends Equatable {
  final String version;
  final int buildNumber;
  final String downloadUrl;
  final String? changelog;
  final bool force;

  const UpdateRelease({
    required this.version,
    required this.buildNumber,
    required this.downloadUrl,
    this.changelog,
    this.force = false,
  });

  @override
  List<Object?> get props => [
    version,
    buildNumber,
    downloadUrl,
    changelog,
    force,
  ];
}
