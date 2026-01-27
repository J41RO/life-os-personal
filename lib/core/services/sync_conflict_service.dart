import '../../domain/entities/backup_metadata.dart';

enum ConflictType {
  none,
  localNewer,
  cloudNewer,
  divergent, // Both changed since last sync (requires common ancestor tracking which is complex, we simplify to timestamp check)
}

enum ConflictResolution {
  useLocal,
  useCloud,
  cancel,
}

class SyncConflictService {
  /// Checks for conflicts between local and cloud metadata.
  ConflictType checkForConflict(BackupMetadata? local, BackupMetadata? cloud) {
    if (local == null && cloud == null) return ConflictType.none;
    if (local != null && cloud == null) return ConflictType.localNewer;
    if (local == null && cloud != null) return ConflictType.cloudNewer;

    // Both exist
    final localTime = local!.lastModified;
    final cloudTime = cloud!.lastModified;

    // Tolerance of a few seconds for network delays/clock drift
    final difference = localTime.difference(cloudTime).inSeconds.abs();
    if (difference < 5) return ConflictType.none;

    if (localTime.isAfter(cloudTime)) {
      return ConflictType.localNewer;
    } else {
      return ConflictType.cloudNewer;
    }
  }

  /// Helper to generate a friendly message describing the conflict.
  String getConflictDescription(BackupMetadata local, BackupMetadata cloud) {
    final localTimeStr = local.lastModified.toLocal().toString().split('.')[0];
    final cloudTimeStr = cloud.lastModified.toLocal().toString().split('.')[0];

    return 'Versión Local:\n'
        'Fecha: $localTimeStr\n'
        'Transacciones: ${local.transactionCount}\n'
        'Dispositivo: ${local.deviceName}\n\n'
        'Versión Nube:\n'
        'Fecha: $cloudTimeStr\n'
        'Transacciones: ${cloud.transactionCount}\n'
        'Dispositivo: ${cloud.deviceName}';
  }
}
