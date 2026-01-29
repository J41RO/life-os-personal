import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

abstract class IBackupService {
  Future<void> backupToGoogleDrive(String accessToken);
  Future<bool> backupToLocal();
}

class BackupServiceImpl implements IBackupService {
  @override
  Future<void> backupToGoogleDrive(String accessToken) async {
    final client = authenticatedClient(
      http.Client(),
      AccessCredentials(
        AccessToken(
          'Bearer',
          accessToken,
          DateTime.now().toUtc().add(const Duration(hours: 1)),
        ),
        null,
        [
          'https://www.googleapis.com/auth/drive.file',
          'https://www.googleapis.com/auth/drive.appdata',
        ],
      ),
    );

    try {
      final driveApi = drive.DriveApi(client);

      // Get DB file
      final dbFolder = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(dbFolder.path, 'life_os_finance.sqlite'));

      if (!dbFile.existsSync()) return;

      final media = drive.Media(dbFile.openRead(), dbFile.lengthSync());
      final driveFile = drive.File();
      driveFile.name =
          'life_os_finance_backup_${DateTime.now().toIso8601String()}.sqlite';

      await driveApi.files.create(driveFile, uploadMedia: media);
    } finally {
      client.close();
    }
  }

  @override
  Future<bool> backupToLocal() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbFolder.path, 'life_os_finance.sqlite'));

    if (!dbFile.existsSync()) return false;

    String? outputFile = await FilePicker.platform.saveFile(
      dialogTitle: 'Guardar respaldo de seguridad',
      fileName: 'life_os_finance_backup.sqlite',
      type: FileType.any,
    );

    if (outputFile != null) {
      await dbFile.copy(outputFile);
      return true;
    }

    return false;
  }
}
