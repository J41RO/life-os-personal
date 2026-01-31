import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

/// Información sobre una actualización disponible
class UpdateInfo {
  final String currentVersion;
  final String newVersion;
  final int buildNumber;
  final String downloadUrl;
  final String changelog;
  final bool isMandatory;

  const UpdateInfo({
    required this.currentVersion,
    required this.newVersion,
    required this.buildNumber,
    required this.downloadUrl,
    required this.changelog,
    required this.isMandatory,
  });
}

/// Servicio para verificar y descargar actualizaciones de la app
/// Conecta con mestocker-core-api para verificar versiones disponibles
class UpdateService {
  // URL base del API de MeStocker (producción)
  static const String _baseUrl = 'https://api.mestocker.com/api/v1';

  // Plataforma actual (windows, android, ios)
  static const String _platform = 'windows';

  final http.Client _httpClient;

  UpdateService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  /// Verifica si hay una nueva versión disponible
  /// Llama al endpoint /updates/check del backend que ya existe
  Future<UpdateInfo?> checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // Llama al endpoint existente en mestocker-core-api
      // Este endpoint compara versiones usando semver y retorna info de actualización
      final response = await _httpClient.get(
        Uri.parse('$_baseUrl/updates/check?current_version=$currentVersion&platform=$_platform'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        // Error del servidor o endpoint no disponible, ignorar silenciosamente
        return null;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // Si no hay actualización disponible, retornar null
      if (data['update_available'] != true) {
        return null;
      }

      return UpdateInfo(
        currentVersion: currentVersion,
        newVersion: data['latest_version'] as String,
        buildNumber: data['build_number'] as int? ?? 0,
        downloadUrl: data['download_url'] as String,
        changelog: data['changelog'] as String? ?? '',
        isMandatory: data['is_mandatory'] as bool? ?? false,
      );
    } catch (e) {
      // Si hay error de conexión o parsing, simplemente retornar null
      // No queremos bloquear la app si el servidor de updates no está disponible
      return null;
    }
  }

  /// Descarga la nueva versión y la ejecuta para actualizar
  /// El nuevo ejecutable se encarga de reemplazar el actual
  ///
  /// Retorna el progreso de descarga como Stream (0.0 a 1.0)
  Stream<double> downloadAndInstall(String downloadUrl) async* {
    try {
      // Obtener directorio temporal para guardar el nuevo ejecutable
      final tempDir = await getTemporaryDirectory();
      final newExePath = '${tempDir.path}\\Life_OS_Finance_update.exe';
      final file = File(newExePath);

      // Iniciar descarga con seguimiento de progreso
      final request = http.Request('GET', Uri.parse(downloadUrl));
      final response = await _httpClient.send(request);

      final contentLength = response.contentLength ?? 0;
      var downloadedBytes = 0;

      // Stream para escribir el archivo mientras descarga
      final sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        downloadedBytes += chunk.length;

        // Emitir progreso (0.0 a 1.0)
        if (contentLength > 0) {
          yield downloadedBytes / contentLength;
        }
      }

      await sink.close();

      // Verificar que el archivo se descargó correctamente
      if (!await file.exists()) {
        throw Exception('El archivo descargado no existe');
      }

      // Ejecutar el nuevo instalador con flag de upgrade
      // El nuevo exe detectará que es una actualización y reemplazará el actual
      await Process.start(
        newExePath,
        ['/UPGRADE', Platform.resolvedExecutable],
        mode: ProcessStartMode.detached,
      );

      // Cerrar la app actual para que el nuevo exe pueda reemplazarla
      exit(0);
    } catch (e) {
      // Si hay error, re-lanzar para que el UI lo maneje
      rethrow;
    }
  }

  /// Obtiene la versión actual de la app
  Future<String> getCurrentVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  void dispose() {
    _httpClient.close();
  }
}
