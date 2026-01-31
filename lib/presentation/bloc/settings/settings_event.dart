import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class FactoryResetRequested extends SettingsEvent {}

class ResetFlowStarted extends SettingsEvent {}

class BackupStarted extends SettingsEvent {
  final bool isLocal;
  const BackupStarted({this.isLocal = false});

  @override
  List<Object?> get props => [isLocal];
}

/// Evento para cargar configuraciones al iniciar la pantalla de settings
class SettingsLoadRequested extends SettingsEvent {}

/// Evento para cambiar el tiempo de inactividad antes del auto-lock
/// Valores: 1, 5, 10, 15, 30 minutos, o 0 para desactivar
class InactivityTimeoutChanged extends SettingsEvent {
  final int minutes;
  const InactivityTimeoutChanged(this.minutes);

  @override
  List<Object?> get props => [minutes];
}
