import 'package:equatable/equatable.dart';

class BackupMetadata extends Equatable {
  final DateTime lastModified;
  final String deviceId;
  final String appVersion;
  final int transactionCount;
  final String deviceName;

  const BackupMetadata({
    required this.lastModified,
    required this.deviceId,
    required this.appVersion,
    required this.transactionCount,
    this.deviceName = 'Unknown Device',
  });

  Map<String, dynamic> toJson() {
    return {
      'lastModified': lastModified.toIso8601String(),
      'deviceId': deviceId,
      'appVersion': appVersion,
      'transactionCount': transactionCount,
      'deviceName': deviceName,
    };
  }

  factory BackupMetadata.fromJson(Map<String, dynamic> json) {
    return BackupMetadata(
      lastModified: DateTime.parse(json['lastModified'] as String),
      deviceId: json['deviceId'] as String,
      appVersion: json['appVersion'] as String,
      transactionCount: (json['transactionCount'] as num).toInt(),
      deviceName: json['deviceName'] as String? ?? 'Unknown Device',
    );
  }

  @override
  List<Object?> get props =>
      [lastModified, deviceId, appVersion, transactionCount, deviceName];
}
