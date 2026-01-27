import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/security/cloud_config.dart';
import '../../core/security/cloud_credentials_service.dart';
import '../../domain/repositories/cloud_storage_repository.dart';
import '../../domain/entities/backup_metadata.dart';

class GoogleDriveRepositoryImpl implements CloudStorageRepository {
  final CloudCredentialsService _credentialsService;

  GoogleDriveRepositoryImpl({
    required CloudCredentialsService credentialsService,
  }) : _credentialsService = credentialsService;

  // --- Mobile/Web Configuration ---
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: CloudConfig.googleScopes,
  );

  AuthClient? _authClient;
  GoogleSignInAccount? _googleUser;
  drive.DriveApi? _driveApi;

  @override
  Future<void> signIn() async {
    // 1. Check if we have valid credentials stored
    final storedCredentials =
        await _credentialsService.getCredentials(CloudProvider.googleDrive);

    if (storedCredentials != null && storedCredentials.isValid) {
      // Restore session from storage
      final accessCredentials = AccessCredentials(
        AccessToken(
          'Bearer',
          storedCredentials.accessToken!,
          storedCredentials.expiresAt!,
        ),
        storedCredentials.refreshToken, // Refresh token
        CloudConfig.googleScopes,
      );

      _authClient = authenticatedClient(
        http.Client(),
        accessCredentials,
      );
      _driveApi = drive.DriveApi(_authClient!);
      return;
    }

    // 2. Perform fresh sign-in if no valid credentials
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      await _signInDesktop();
    } else {
      await _signInMobile();
    }
  }

  Future<void> _signInMobile() async {
    try {
      _googleUser = await _googleSignIn.signIn();
      if (_googleUser != null) {
        _authClient = await _googleSignIn.authenticatedClient();
        if (_authClient != null) {
          _driveApi = drive.DriveApi(_authClient!);

          // Save credentials logic for mobile could be added here if we can extract tokens
          // typically GoogleSignIn manages this, but for unified architecture we might want to store it too.
          // For now, relying on GoogleSignIn's internal session for Mobile.
        }
      }
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  Future<void> _signInDesktop() async {
    try {
      // 1. Create Loopback Server
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      final redirectUri = 'http://localhost:$port';

      // 2. Build Auth URL
      const clientId = CloudConfig.googleClientId;
      final scopesJoined = CloudConfig.googleScopes.join(' ');

      // Using implicit flow or code flow? Code flow is better.
      // We will use a standard OAuth2 URL construction manually to avoid googleapis_auth console blocking
      final authUrl = Uri.parse('https://accounts.google.com/o/oauth2/v2/auth?'
          'scope=$scopesJoined&'
          'response_type=code&'
          'redirect_uri=$redirectUri&'
          'client_id=$clientId');

      // 3. Launch URL
      if (await canLaunchUrl(authUrl)) {
        await launchUrl(authUrl, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('No se pudo abrir el navegador para autenticar.');
      }

      // 4. Wait for code
      String? code;
      await for (final request in server) {
        final uri = request.uri;
        code = uri.queryParameters['code'];

        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.html
          ..write(
              '<html><body><h1>Autenticacion exitosa!</h1><p>Puedes cerrar esta ventana y volver a la App.</p><script>window.close();</script></body></html>');
        await request.response.close();

        break; // Stop listening after first request
      }
      await server.close();

      if (code == null) {
        throw Exception('No se recibió el código de autorización.');
      }

      // 5. Exchange code for tokens
      // Note: For installed apps, client_secret is technically required but can be empty or dummy if not strictly enforced,
      // BUT Google typically enforces it. Creating a "Desktop" client ID in GCP gives a secret.
      // For this dynamic fix without asking user for secret, we might hit a wall if we don't have it.
      // However, we can try using googleapis_auth which handles this IF we used their function.
      // Let's try to exchange.

      final tokenEndpoint = Uri.parse('https://oauth2.googleapis.com/token');
      final response = await http.post(tokenEndpoint, body: {
        'client_id': clientId,
        'client_secret': CloudConfig.googleClientSecret,
        'code': code,
        'grant_type': 'authorization_code',
        'redirect_uri': redirectUri,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final accessToken = data['access_token'];
        final expiresIn = data['expires_in'];
        final refreshToken = data[
            'refresh_token']; // Only on first consent or if access_type=offline

        // Reconstruct credentials
        final accessCredentials = AccessCredentials(
            AccessToken('Bearer', accessToken,
                DateTime.now().toUtc().add(Duration(seconds: expiresIn))),
            refreshToken,
            CloudConfig.googleScopes);

        _authClient = authenticatedClient(http.Client(), accessCredentials);
        _driveApi = drive.DriveApi(_authClient!);

        // 6. Fetch User Info (Email)
        String? userEmail;
        try {
          final about = await _driveApi!.about.get($fields: 'user');
          userEmail = about.user?.emailAddress;
        } catch (e) {
          debugPrint('Could not fetch user email: $e');
        }

        // 7. Save credentials securely
        await _credentialsService.saveCredentials(
          CloudProvider.googleDrive,
          CloudCredentials(
            accessToken: accessToken,
            refreshToken: refreshToken as String?,
            expiresAt: DateTime.now().toUtc().add(Duration(seconds: expiresIn)),
            userEmail: userEmail,
          ),
        );
      } else {
        throw Exception('Error intercambiando token: ${response.body}');
      }
    } catch (e) {
      throw Exception('Desktop Sign In failed: $e');
    }
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      _authClient?.close();
      _authClient = null;
      _driveApi = null;
      // Clear stored credentials
      await _credentialsService.deleteCredentials(CloudProvider.googleDrive);
    } else {
      await _googleSignIn.signOut();
      _authClient = null;
      _driveApi = null;
      _googleUser = null;
    }
  }

  @override
  Future<String?> getCurrentUserEmail() async {
    // 1. Try to get from stored credentials first (Desktop)
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final stored =
          await _credentialsService.getCredentials(CloudProvider.googleDrive);
      if (stored?.userEmail != null) {
        return stored!.userEmail;
      }

      if (_driveApi != null) {
        try {
          final about = await _driveApi!.about.get($fields: 'user');
          final email = about.user?.emailAddress;
          // Optionally update stored email if it was missing
          return email;
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    // 2. Mobile Logic
    else {
      // If null, try silent sign in to restore session
      if (_googleUser == null) {
        try {
          _googleUser = await _googleSignIn.signInSilently();
          if (_googleUser != null) {
            _authClient = await _googleSignIn.authenticatedClient();
            if (_authClient != null) {
              _driveApi = drive.DriveApi(_authClient!);
            }
          }
        } catch (_) {}
      }
      return _googleUser?.email;
    }
  }

  @override
  Future<bool> isSignedIn() async {
    // Check credentials service first
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final isValid = await _credentialsService
          .hasValidCredentials(CloudProvider.googleDrive);
      if (isValid) {
        // Restore client if needed?
        // Usually signIn() is called before actions, or we should auto-restore here.
        // For checking status, just valid credentials is enough indication it IS signed in (persisted).
        // But if _driveApi is null, we might want to initialize it?
        if (_driveApi == null) {
          await signIn(); // Try to restore session
        }
        return _driveApi != null;
      }
      return false;
    }

    final email = await getCurrentUserEmail();
    return email != null;
  }

  @override
  Future<UploadResult> uploadFile(File file, String remoteName) async {
    if (_driveApi == null) await signIn();
    if (_driveApi == null) throw Exception('Not signed in');

    final folderId = await _getOrCreateAppFolderId();
    final existingFileId = await _findFileId(remoteName, folderId);
    final media = drive.Media(file.openRead(), await file.length());

    if (existingFileId != null) {
      final driveFile = drive.File();
      final result = await _driveApi!.files.update(
        driveFile,
        existingFileId,
        uploadMedia: media,
        $fields: 'id, size',
      );
      return UploadResult(
        result.id!,
        int.tryParse(result.size ?? '0') ?? 0,
      );
    } else {
      final driveFile = drive.File()
        ..name = remoteName
        ..parents = [folderId];
      final result = await _driveApi!.files.create(
        driveFile,
        uploadMedia: media,
        $fields: 'id, size',
      );
      return UploadResult(
        result.id!,
        int.tryParse(result.size ?? '0') ?? 0,
      );
    }
  }

  @override
  Future<int?> getFileSize(String remoteName) async {
    if (_driveApi == null) await signIn();
    if (_driveApi == null) throw Exception('Not signed in');

    final folderId = await _getOrCreateAppFolderId();
    final fileId = await _findFileId(remoteName, folderId);

    if (fileId == null) return null;

    final file = await _driveApi!.files.get(
      fileId,
      $fields: 'size',
    ) as drive.File;

    return int.tryParse(file.size ?? '0');
  }

  @override
  Future<int?> getFileSizeById(String fileId) async {
    if (_driveApi == null) await signIn();
    if (_driveApi == null) throw Exception('Not signed in');

    try {
      final file = await _driveApi!.files.get(
        fileId,
        $fields: 'size, trashed',
      ) as drive.File;

      if (file.trashed == true) return null;
      return int.tryParse(file.size ?? '0');
    } catch (e) {
      debugPrint('Error getting file size by ID: $e');
      return null;
    }
  }

  @override
  Future<File?> downloadFile(String remoteName) async {
    if (_driveApi == null) await signIn();
    if (_driveApi == null) throw Exception('Not signed in');

    final folderId = await _getOrCreateAppFolderId();
    final fileId = await _findFileId(remoteName, folderId);

    if (fileId == null) return null;

    final driveFile = await _driveApi!.files.get(fileId,
        downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;

    final dir = await getTemporaryDirectory();
    final localFile = File('${dir.path}/$remoteName');

    final List<int> dataStore = [];
    await driveFile.stream.listen((data) {
      dataStore.addAll(data);
    }).asFuture();

    await localFile.writeAsBytes(dataStore);
    return localFile;
  }

  @override
  Future<void> uploadMetadata(
      BackupMetadata metadata, String remoteName) async {
    if (_driveApi == null) await signIn();
    if (_driveApi == null) throw Exception('Not signed in');

    final jsonContent = jsonEncode(metadata.toJson());
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/$remoteName');
    await tempFile.writeAsString(jsonContent);

    try {
      await uploadFile(tempFile, remoteName);
    } finally {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  }

  @override
  Future<BackupMetadata?> downloadMetadata(String remoteName) async {
    if (_driveApi == null) await signIn();
    if (_driveApi == null) throw Exception('Not signed in');

    try {
      // Re-use downloadFile logic but we can't easily reuse it because it writes to specific path
      // Actally downloadFile takes remoteName but returns file in temp dir.
      // We can use downloadFile directly!
      final downloadedFile = await downloadFile(remoteName);

      if (downloadedFile == null) return null;

      final content = await downloadedFile.readAsString();
      final json = jsonDecode(content);
      return BackupMetadata.fromJson(json);
    } catch (e) {
      debugPrint('Error downloading metadata: $e');
      return null;
    }
  }

  // --- Helper Methods ---

  Future<String> _getOrCreateAppFolderId() async {
    const query =
        "mimeType = 'application/vnd.google-apps.folder' and name = '${CloudConfig.appFolderName}' and trashed = false";
    final fileList = await _driveApi!.files.list(q: query);

    if (fileList.files != null && fileList.files!.isNotEmpty) {
      return fileList.files!.first.id!;
    }

    final folder = drive.File()
      ..name = CloudConfig.appFolderName
      ..mimeType = 'application/vnd.google-apps.folder';

    final createdFolder = await _driveApi!.files.create(folder);
    return createdFolder.id!;
  }

  Future<String?> _findFileId(String name, String parentId) async {
    final query =
        "name = '$name' and '$parentId' in parents and trashed = false";
    final fileList = await _driveApi!.files.list(q: query);

    if (fileList.files != null && fileList.files!.isNotEmpty) {
      return fileList.files!.first.id;
    }
    return null;
  }
}
