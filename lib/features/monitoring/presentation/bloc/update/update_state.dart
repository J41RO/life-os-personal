import 'package:equatable/equatable.dart';
import '../../../domain/entities/app_update_info.dart';

abstract class UpdateState extends Equatable {
  const UpdateState();

  @override
  List<Object?> get props => [];
}

class UpdateInitial extends UpdateState {}

class UpdateChecking extends UpdateState {}

class UpdateAvailable extends UpdateState {
  final AppUpdateInfo updateInfo;
  const UpdateAvailable(this.updateInfo);

  @override
  List<Object?> get props => [updateInfo];
}

class NoUpdateAvailable extends UpdateState {}

class UpdateError extends UpdateState {
  final String message;
  const UpdateError(this.message);

  @override
  List<Object?> get props => [message];
}
