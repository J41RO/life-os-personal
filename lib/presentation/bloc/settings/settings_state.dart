import 'package:equatable/equatable.dart';

enum SettingsStatus { initial, loading, backupInProgress, success, failure }

/// Opciones disponibles para el timeout de inactividad (en minutos)
/// 0 = desactivado (nunca bloquear)
const Map<int, String> inactivityTimeoutOptions = {
  1: '1 minuto',
  5: '5 minutos',
  10: '10 minutos',
  15: '15 minutos',
  30: '30 minutos',
  0: 'Nunca',
};

class SettingsState extends Equatable {
  final SettingsStatus status;
  final String? message;
  final bool googleDriveBackupDone;
  final bool localBackupDone;
  /// Tiempo de inactividad en minutos antes del auto-lock (0 = desactivado)
  final int inactivityTimeout;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.message,
    this.googleDriveBackupDone = false,
    this.localBackupDone = false,
    this.inactivityTimeout = 5, // Default: 5 minutos
  });

  SettingsState copyWith({
    SettingsStatus? status,
    String? message,
    bool? googleDriveBackupDone,
    bool? localBackupDone,
    int? inactivityTimeout,
  }) {
    return SettingsState(
      status: status ?? this.status,
      message: message ?? this.message,
      googleDriveBackupDone:
          googleDriveBackupDone ?? this.googleDriveBackupDone,
      localBackupDone: localBackupDone ?? this.localBackupDone,
      inactivityTimeout: inactivityTimeout ?? this.inactivityTimeout,
    );
  }

  @override
  List<Object?> get props => [
    status,
    message,
    googleDriveBackupDone,
    localBackupDone,
    inactivityTimeout,
  ];
}
