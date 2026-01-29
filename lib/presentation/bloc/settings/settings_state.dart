import 'package:equatable/equatable.dart';

enum SettingsStatus { initial, loading, backupInProgress, success, failure }

class SettingsState extends Equatable {
  final SettingsStatus status;
  final String? message;
  final bool googleDriveBackupDone;
  final bool localBackupDone;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.message,
    this.googleDriveBackupDone = false,
    this.localBackupDone = false,
  });

  SettingsState copyWith({
    SettingsStatus? status,
    String? message,
    bool? googleDriveBackupDone,
    bool? localBackupDone,
  }) {
    return SettingsState(
      status: status ?? this.status,
      message: message ?? this.message,
      googleDriveBackupDone:
          googleDriveBackupDone ?? this.googleDriveBackupDone,
      localBackupDone: localBackupDone ?? this.localBackupDone,
    );
  }

  @override
  List<Object?> get props => [
    status,
    message,
    googleDriveBackupDone,
    localBackupDone,
  ];
}
