import 'dart:io';
import '../entities/backup_metadata.dart';

class UploadResult {
  final String id;
  final int size;
  UploadResult(this.id, this.size);
}

abstract class CloudStorageRepository {
  /// Signs the user in to the cloud provider.
  Future<void> signIn();

  /// Signs the user out.
  Future<void> signOut();

  /// Returns the current signed-in user's email, or null.
  Future<String?> getCurrentUserEmail();

  /// Checks if the user is currently signed in.
  Future<bool> isSignedIn();

  /// Uploads a file to the configured app folder.
  /// [file] is the local file to upload.
  /// [remoteName] is the name to ensure in the cloud (e.g. 'backup.db.aes').
  /// Returns the result containing ID and verified size.
  Future<UploadResult> uploadFile(File file, String remoteName);

  /// Returns the size of the remote file in bytes, or null if not found.
  Future<int?> getFileSize(String remoteName);

  /// Returns the size of the remote file by ID (Strong Consistency).
  Future<int?> getFileSizeById(String fileId);

  /// Downloads a file from the app folder.
  /// Returns the downloaded File (usually to a temp path).
  Future<File?> downloadFile(String remoteName);

  /// Uploads metadata file.
  Future<void> uploadMetadata(BackupMetadata metadata, String remoteName);

  /// Downloads metadata file.
  Future<BackupMetadata?> downloadMetadata(String remoteName);
}
