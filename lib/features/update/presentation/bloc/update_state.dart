import 'package:equatable/equatable.dart';
import '../../../../features/update/data/services/update_checker_service.dart';

abstract class UpdateEvent extends Equatable {
  const UpdateEvent();
  @override
  List<Object> get props => [];
}

class CheckForUpdatesEvent extends UpdateEvent {}

class StartPollingEvent extends UpdateEvent {}

class DownloadUpdateEvent extends UpdateEvent {
  final String url;
  const DownloadUpdateEvent(this.url);
}

class UpdateState extends Equatable {
  final bool isChecking;
  final UpdateInfo? updateInfo;
  final bool isDownloading;
  final double progress;
  final String? error;

  const UpdateState({
    this.isChecking = false,
    this.updateInfo,
    this.isDownloading = false,
    this.progress = 0.0,
    this.error,
  });

  UpdateState copyWith({
    bool? isChecking,
    UpdateInfo? updateInfo,
    bool? isDownloading,
    double? progress,
    String? error,
  }) {
    return UpdateState(
      isChecking: isChecking ?? this.isChecking,
      updateInfo: updateInfo ?? this.updateInfo,
      isDownloading: isDownloading ?? this.isDownloading,
      progress: progress ?? this.progress,
      error:
          error, // If passed null, it stays null unless explicitly handled. Actually simpler to just nullable logic.
      // Error usually clears on new action.
    );
  }

  @override
  List<Object?> get props =>
      [isChecking, updateInfo, isDownloading, progress, error];
}
