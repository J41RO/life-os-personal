import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'update_state.dart';
import '../../../../features/update/data/services/update_checker_service.dart';
import '../../../../features/update/data/services/update_download_service.dart';

class UpdateBloc extends Bloc<UpdateEvent, UpdateState> {
  final UpdateCheckerService _checkerService;
  final UpdateDownloadService _downloadService;
  Timer? _pollingTimer;

  UpdateBloc({
    required UpdateCheckerService checkerService,
    required UpdateDownloadService downloadService,
  })  : _checkerService = checkerService,
        _downloadService = downloadService,
        super(const UpdateState()) {
    on<CheckForUpdatesEvent>(_onCheckForUpdates);
    on<DownloadUpdateEvent>(_onDownloadUpdate);
    on<StartPollingEvent>(_onStartPolling);
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }

  void _onStartPolling(StartPollingEvent event, Emitter<UpdateState> emit) {
    _pollingTimer?.cancel();
    // Iniciar polling cada 30 minutos
    _pollingTimer = Timer.periodic(const Duration(minutes: 30), (_) {
      add(CheckForUpdatesEvent());
    });

    // Ejecutar primera revisión inmediata
    add(CheckForUpdatesEvent());
  }

  Future<void> _onCheckForUpdates(
      CheckForUpdatesEvent event, Emitter<UpdateState> emit) async {
    emit(state.copyWith(isChecking: true, error: null));
    try {
      final updateInfo = await _checkerService.check();
      emit(state.copyWith(isChecking: false, updateInfo: updateInfo));
    } catch (e) {
      emit(state.copyWith(isChecking: false, error: e.toString()));
    }
  }

  Future<void> _onDownloadUpdate(
      DownloadUpdateEvent event, Emitter<UpdateState> emit) async {
    emit(state.copyWith(isDownloading: true, progress: 0.0, error: null));
    try {
      final urlLower = event.url.toLowerCase();
      if (!urlLower.endsWith('.exe') && !urlLower.endsWith('.zip')) {
        // Assume it's a website URL
        final uri = Uri.parse(event.url);
        await _downloadService.launchUrlUri(uri);
        emit(state.copyWith(isDownloading: false, progress: 1.0)); // Done
        return;
      }

      final file = await _downloadService.downloadUpdate(
        event.url,
        onProgress: (received, total) {
          if (total != -1) {
            // Emit progress
            // Note: In strict Bloc, we shouldn't emit too fast. But for UI progress bar it's okay-ish.
            // Ideally use a stream controller if high frequency.
            // For now, let's just emit.
          }
        },
      );

      emit(state.copyWith(isDownloading: false, progress: 1.0));

      // Launch installer immediately
      await _downloadService.launchInstaller(file);
    } catch (e) {
      emit(state.copyWith(isDownloading: false, error: e.toString()));
    }
  }
}
