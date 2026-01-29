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
