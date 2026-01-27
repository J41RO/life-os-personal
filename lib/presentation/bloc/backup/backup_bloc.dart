import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/security/encryption_service.dart';
import '../../../domain/repositories/cloud_storage_repository.dart';
import '../../../data/datasources/local/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/services/sync_conflict_service.dart';
import '../../../domain/entities/backup_metadata.dart';

// --- Events ---
abstract class BackupEvent extends Equatable {
  const BackupEvent();
  @override
  List<Object?> get props => [];
}

class ConnectCloudEvent extends BackupEvent {}

class DisconnectCloudEvent extends BackupEvent {}

class CheckBackupStatusEvent extends BackupEvent {}

class CreateBackupEvent extends BackupEvent {
  final int userId; // Encrypt with User Key
  final String password;
  const CreateBackupEvent(this.userId, this.password);
}

class RestoreBackupEvent extends BackupEvent {
  final int userId;
  final String password;
  const RestoreBackupEvent(this.userId, this.password);
}

class ResolveConflictEvent extends BackupEvent {
  final ConflictResolution resolution;
  final int userId;
  final String password;
  const ResolveConflictEvent(this.resolution, this.userId, this.password);
}

// --- State ---
enum CloudStatus {
  disconnected,
  connected,
  checking,
  backingUp,
  restoring,
  conflict, // New status
  error
}

class BackupState extends Equatable {
  final CloudStatus status;
  final String? userEmail;
  final DateTime? lastBackupDate;
  final String? errorMessage;
  final BackupMetadata? localMetadata;
  final BackupMetadata? cloudMetadata;
  final ConflictType? conflictType;

  const BackupState({
    this.status = CloudStatus.disconnected,
    this.userEmail,
    this.lastBackupDate,
    this.errorMessage,
    this.localMetadata,
    this.cloudMetadata,
    this.conflictType,
  });

  BackupState copyWith({
    CloudStatus? status,
    String? userEmail,
    DateTime? lastBackupDate,
    String? errorMessage,
    BackupMetadata? localMetadata,
    BackupMetadata? cloudMetadata,
    ConflictType? conflictType,
  }) {
    return BackupState(
      status: status ?? this.status,
      userEmail: userEmail ?? this.userEmail,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
      errorMessage: errorMessage,
      localMetadata: localMetadata ?? this.localMetadata,
      cloudMetadata: cloudMetadata ?? this.cloudMetadata,
      conflictType: conflictType ?? this.conflictType,
    );
  }

  @override
  List<Object?> get props => [status, userEmail, lastBackupDate, errorMessage];
}

// --- Bloc ---
// --- Bloc ---
class BackupBloc extends Bloc<BackupEvent, BackupState> {
  final CloudStorageRepository _cloudRepository;
  final EncryptionService _encryptionService;
  final DatabaseHelper _dbHelper;
  final SyncConflictService _conflictService;

  static const String _remoteFileName = 'lifeos_backup.db.aes';
  static const String _remoteMetaName = 'backup_meta.json';

  BackupBloc({
    required CloudStorageRepository cloudRepository,
    required EncryptionService encryptionService,
    required DatabaseHelper dbHelper,
    required SyncConflictService conflictService,
  })  : _cloudRepository = cloudRepository,
        _encryptionService = encryptionService,
        _dbHelper = dbHelper,
        _conflictService = conflictService,
        super(const BackupState()) {
    on<ConnectCloudEvent>(_onConnectCloud);
    on<DisconnectCloudEvent>(_onDisconnectCloud);
    on<CheckBackupStatusEvent>(_onCheckBackupStatus);
    on<CreateBackupEvent>(_onCreateBackup);
    on<RestoreBackupEvent>(_onRestoreBackup);
    on<ResolveConflictEvent>(_onResolveConflict);
  }

  Future<void> _onConnectCloud(
      ConnectCloudEvent event, Emitter<BackupState> emit) async {
    emit(state.copyWith(status: CloudStatus.checking));
    try {
      await _cloudRepository.signIn();
      final email = await _cloudRepository.getCurrentUserEmail();
      emit(state.copyWith(status: CloudStatus.connected, userEmail: email));
      add(CheckBackupStatusEvent());
    } catch (e) {
      emit(state.copyWith(
          status: CloudStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onDisconnectCloud(
      DisconnectCloudEvent event, Emitter<BackupState> emit) async {
    await _cloudRepository.signOut();
    emit(const BackupState(status: CloudStatus.disconnected));
  }

  Future<void> _onCheckBackupStatus(
      CheckBackupStatusEvent event, Emitter<BackupState> emit) async {
    // Try to restore session
    try {
      if (await _cloudRepository.isSignedIn()) {
        final email = await _cloudRepository.getCurrentUserEmail();
        // Restore connected state
        emit(state.copyWith(status: CloudStatus.connected, userEmail: email));

        final metadata =
            await _cloudRepository.downloadMetadata(_remoteMetaName);
        if (metadata != null) {
          emit(state.copyWith(
              lastBackupDate: metadata.lastModified, cloudMetadata: metadata));
        }
      }
    } catch (_) {}
  }

  Future<void> _onCreateBackup(
      CreateBackupEvent event, Emitter<BackupState> emit) async {
    if (state.status != CloudStatus.connected) return;

    emit(state.copyWith(status: CloudStatus.backingUp));
    try {
      // 1. Get DB Path
      final dbPath = await _dbHelper.getDatabasePath();
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        throw Exception("No local database found");
      }

      // 2. Encrypt
      final encryptedFile =
          await _encryptionService.encryptFile(dbFile, event.password);

      // 3. Upload File
      await _cloudRepository.uploadFile(encryptedFile, _remoteFileName);

      // 4. Create & Upload Metadata
      final transactionCount = await _getTransactionCount();
      final metadata = BackupMetadata(
        lastModified: DateTime.now(),
        deviceId: Platform.localHostname, // Simple ID
        appVersion: '1.0.0', // TODO: Get real version
        transactionCount: transactionCount,
        deviceName: Platform.operatingSystem,
      );

      await _cloudRepository.uploadMetadata(metadata, _remoteMetaName);

      emit(state.copyWith(
          status: CloudStatus.connected,
          lastBackupDate: DateTime.now(),
          cloudMetadata: metadata));
    } catch (e) {
      emit(state.copyWith(
          status: CloudStatus.error, errorMessage: "Backup failed: $e"));
      // Revert to connected
      emit(state.copyWith(status: CloudStatus.connected));
    }
  }

  Future<void> _onRestoreBackup(
      RestoreBackupEvent event, Emitter<BackupState> emit) async {
    if (state.status != CloudStatus.connected) return;

    emit(state.copyWith(status: CloudStatus.checking)); // checking conflict

    try {
      // 1. Check for Conflict
      final cloudMetadata =
          await _cloudRepository.downloadMetadata(_remoteMetaName);

      // If we have cloud metadata, we should compare with local state
      // We construct a "Local Metadata" representation
      final dbPath = await _dbHelper.getDatabasePath();
      final dbFile = File(dbPath);
      BackupMetadata? localMetadata;

      if (await dbFile.exists()) {
        final stat = await dbFile.stat();
        final transactionCount = await _getTransactionCount();
        localMetadata = BackupMetadata(
          lastModified: stat.modified,
          deviceId: Platform.localHostname,
          appVersion: '1.0.0',
          transactionCount: transactionCount,
          deviceName: Platform.operatingSystem,
        );
      }

      final conflict =
          _conflictService.checkForConflict(localMetadata, cloudMetadata);

      if (conflict == ConflictType.localNewer ||
          conflict == ConflictType.divergent) {
        // CONFLICT DETECTED
        emit(state.copyWith(
          status: CloudStatus.conflict,
          conflictType: conflict,
          localMetadata: localMetadata,
          cloudMetadata: cloudMetadata,
        ));
        return; // Stop flow, wait for user resolution
      }

      // If no conflict or Cloud Newer, proceed to restore
      await _performRestore(event.userId, event.password, emit);
    } catch (e) {
      emit(state.copyWith(
          status: CloudStatus.error, errorMessage: "Restore failed: $e"));
      emit(state.copyWith(status: CloudStatus.connected));
    }
  }

  Future<void> _onResolveConflict(
      ResolveConflictEvent event, Emitter<BackupState> emit) async {
    if (event.resolution == ConflictResolution.cancel) {
      emit(state.copyWith(status: CloudStatus.connected));
      return;
    }

    if (event.resolution == ConflictResolution.useLocal) {
      // User chose Local -> Overwrite Cloud (Create Backup)
      add(CreateBackupEvent(event.userId, event.password));
    } else {
      // User chose Cloud -> Overwrite Local (Restore)
      emit(state.copyWith(status: CloudStatus.restoring));
      try {
        await _performRestore(event.userId, event.password, emit);
      } catch (e) {
        emit(state.copyWith(
            status: CloudStatus.error, errorMessage: e.toString()));
        emit(state.copyWith(status: CloudStatus.connected));
      }
    }
  }

  Future<void> _performRestore(
      int userId, String password, Emitter<BackupState> emit) async {
    emit(state.copyWith(status: CloudStatus.restoring));

    final encryptedFile = await _cloudRepository.downloadFile(_remoteFileName);
    if (encryptedFile == null) {
      throw Exception("No backup found in cloud");
    }

    final decryptedFile =
        await _encryptionService.decryptFile(encryptedFile, password);

    await _dbHelper.close();

    final dbPath = await _dbHelper.getDatabasePath();
    final currentDbFile = File(dbPath);

    await decryptedFile.copy(currentDbFile.path);

    emit(state.copyWith(status: CloudStatus.connected));
  }

  Future<int> _getTransactionCount() async {
    try {
      final db = await _dbHelper.database;
      final result =
          await db.rawQuery('SELECT COUNT(*) as count FROM transactions');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
