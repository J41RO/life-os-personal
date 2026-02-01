import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract class IBackupService {
  Future<bool> backupToLocal();
  Future<bool> backupToGoogleDrive(String accessToken);
  Future<void> performSecureWipe();
}

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}

class BackupService implements IBackupService {
  final FlutterSecureStorage _secureStorage;

  BackupService({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  @override
  Future<bool> backupToLocal() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(dbFolder.path, 'life_os_finance.sqlite'));

      if (!await dbFile.exists()) return false;

      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Guardar respaldo de Life OS Finance',
        fileName: 'LifeOS_Backup_${DateTime.now().millisecondsSinceEpoch}.db',
        type: FileType.any,
      );

      if (result != null) {
        await dbFile.copy(result);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> backupToGoogleDrive(String accessToken) async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(dbFolder.path, 'life_os_finance.sqlite'));

      if (!await dbFile.exists()) return false;

      final authHeaders = {'Authorization': 'Bearer $accessToken'};
      final authenticateClient = GoogleAuthClient(authHeaders);
      final driveApi = drive.DriveApi(authenticateClient);

      final driveFile = drive.File();
      driveFile.name =
          'LifeOS_Cloud_Backup_${DateTime.now().millisecondsSinceEpoch}.db';
      driveFile.parents = ['appDataFolder'];

      final media = drive.Media(dbFile.openRead(), await dbFile.length());

      await driveApi.files.create(driveFile, uploadMedia: media);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> performSecureWipe() async {
    // 1. Borrar base de datos
    final dbFolder = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbFolder.path, 'life_os_finance.sqlite'));
    if (await dbFile.exists()) {
      await dbFile.delete();
    }

    // 2. Borrar llaves y sesiones
    await _secureStorage.deleteAll();

    // 3. Borrar archivos temporales
    final tempDir = await getTemporaryDirectory();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  }
}
