import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/i_user_repository.dart';
import '../../../../data/services/backup_service.dart';
import '../../../../data/datasources/remote/google_auth_data_source_impl.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final IUserRepository userRepository;
  final IBackupService backupService;
  final GoogleAuthDataSourceImpl googleAuthDataSource;

  SettingsBloc({
    required this.userRepository,
    required this.backupService,
    required this.googleAuthDataSource,
  }) : super(const SettingsState()) {
    on<SettingsLoadRequested>(_onSettingsLoadRequested);
    on<InactivityTimeoutChanged>(_onInactivityTimeoutChanged);
    on<BackupStarted>(_onBackupStarted);
    on<ResetFlowStarted>(_onResetFlowStarted);
    on<FactoryResetRequested>(_onFactoryResetRequested);
  }

  /// Carga las configuraciones guardadas al iniciar la pantalla
  Future<void> _onSettingsLoadRequested(
    SettingsLoadRequested event,
    Emitter<SettingsState> emit,
  ) async {
    final timeout = await userRepository.getInactivityTimeout();
    emit(state.copyWith(inactivityTimeout: timeout));
  }

  /// Cambia el tiempo de inactividad para auto-lock
  /// También notifica al AuthBloc para que actualice su timer
  Future<void> _onInactivityTimeoutChanged(
    InactivityTimeoutChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await userRepository.setInactivityTimeout(event.minutes);
    emit(state.copyWith(inactivityTimeout: event.minutes));
  }

  Future<void> _onResetFlowStarted(
    ResetFlowStarted event,
    Emitter<SettingsState> emit,
  ) async {
    // Si ya se hizo el backup de Drive, no hacer nada o simplemente notificar
    if (state.googleDriveBackupDone) return;

    // Disparamos el backup de Drive automáticamente
    add(const BackupStarted(isLocal: false));
  }

  Future<void> _onBackupStarted(
    BackupStarted event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.backupInProgress));

    if (event.isLocal) {
      final success = await backupService.backupToLocal();
      if (success) {
        emit(
          state.copyWith(status: SettingsStatus.initial, localBackupDone: true),
        );
      } else {
        emit(
          state.copyWith(
            status: SettingsStatus.failure,
            message: 'Backup local cancelado o fallido',
          ),
        );
      }
    } else {
      try {
        // Intentamos obtener el token de la caché primero (SILENCIOSO)
        String? token = await googleAuthDataSource.getAccessToken();

        // Si no hay token en caché, intentamos Google Sign In
        if (token == null) {
          await googleAuthDataSource.signIn();
          token = await googleAuthDataSource.getAccessToken();
        }

        if (token != null) {
          await backupService.backupToGoogleDrive(token);
          emit(
            state.copyWith(
              status: SettingsStatus.initial,
              googleDriveBackupDone: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: SettingsStatus.failure,
              message: 'No se pudo obtener el token de acceso de Google',
            ),
          );
        }
      } catch (e) {
        emit(
          state.copyWith(
            status: SettingsStatus.failure,
            message: 'Error en backup de Google Drive: $e',
          ),
        );
      }
    }
  }

  Future<void> _onFactoryResetRequested(
    FactoryResetRequested event,
    Emitter<SettingsState> emit,
  ) async {
    if (!state.googleDriveBackupDone || !state.localBackupDone) {
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          message: 'Debes completar ambos backups antes del reset',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SettingsStatus.loading));
    final result = await userRepository.factoryReset();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SettingsStatus.failure,
          message: 'Error durante el reset',
        ),
      ),
      (_) => emit(state.copyWith(status: SettingsStatus.success)),
    );
  }
}
