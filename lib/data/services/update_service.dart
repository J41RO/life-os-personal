import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/update_release.dart';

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
  Future<UpdateRelease?> checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 1;

      print('DEBUG: Checking for updates...');
      print('DEBUG: currentVersion: $currentVersion');
      print('DEBUG: currentBuild: $currentBuild');

      final url =
          '$_baseUrl/updates/check?current_version=$currentVersion&current_build=$currentBuild&platform=$_platform';
      print('DEBUG: Request URL: $url');

      final response = await _httpClient
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      print('DEBUG: Response Status: ${response.statusCode}');
      print('DEBUG: Response Body: ${response.body}');

      if (response.statusCode != 200) {
        // Error del servidor o endpoint no disponible, ignorar silenciosamente
        return null;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      // Si no hay actualización disponible, retornar null
      if (data['update_available'] != true) {
        return null;
      }

      // HOTFIX: El backend puede retornar la URL del ZIP antiguo.
      // Forzamos el uso de 'setup.exe' que es el estándar del nuevo instalador.
      String rawUrl = data['download_url'] as String;
      if (rawUrl.endsWith('.zip')) {
        // Reemplaza la última parte de la URL con 'setup.exe'
        // Ej: .../v0.9.7/Archivo.zip -> .../v0.9.7/setup.exe
        final lastSlash = rawUrl.lastIndexOf('/');
        if (lastSlash != -1) {
          rawUrl = '${rawUrl.substring(0, lastSlash)}/setup.exe';
        }
      }

      return UpdateRelease(
        version: data['latest_version'] as String,
        buildNumber: data['build_number'] as int? ?? 1,
        downloadUrl: rawUrl,
        changelog: data['changelog'] as String? ?? '',
        force: data['is_mandatory'] as bool? ?? false,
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
      final newExePath = '${tempDir.path}\\setup.exe';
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

      // Validación SIMPLE para evitar error "ProcessException... incompatible"
      // Verificar que sea un ejecutable válido (cabecera 'MZ')
      final bytes = await file.openRead(0, 2).first;
      if (bytes.length < 2 || bytes[0] != 0x4D || bytes[1] != 0x5A) {
        String preview;
        try {
          // Intentar leer como texto
          final content = await file.readAsString();
          preview = content.length > 100 ? content.substring(0, 100) : content;
        } catch (_) {
          // Si falla (ej: es binario pero no exe), mostrar mensaje genérico
          preview = "<Binary Data>";
        }
        throw Exception(
          'El archivo descargado NO es un ejecutable válido (Header MZ incorrecto). Contenido preview: $preview',
        );
      }

      // Ejecutar el nuevo instalador (Inno Setup)
      // /VERYSILENT: No preguntar nada
      // /SUPPRESSMSGBOXES: No mostrar diálogos
      // /NORESTART: No reiniciar Windows automáticamente (opcional, pero buena práctica)
      await Process.start(newExePath, [
        '/VERYSILENT',
        '/SUPPRESSMSGBOXES',
        '/NORESTART',
      ], mode: ProcessStartMode.detached);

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
