import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
// import 'package:googleapis_auth/auth_io.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:googleapis/oauth2/v2.dart' as oauth2;
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter_dotenv/flutter_dotenv.dart';

class GoogleAuthService {
  static String get _clientId => dotenv.env['GOOGLE_CLIENT_ID'] ?? '';
  static String get _clientSecret => dotenv.env['GOOGLE_CLIENT_SECRET'] ?? '';

  static final _googleSignIn = GoogleSignIn(
    clientId: _clientId,
    scopes: [
      'email',
      'profile',
      'https://www.googleapis.com/auth/drive.file', // For automatic backup
    ],
  );

  /// Inicia el flujo de logueo con Google
  /// Retorna un objeto compatible con la info básica de usuario (displayName, email, photoUrl)
  Future<GoogleSignInAccount?> signIn() async {
    try {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.windows ||
              defaultTargetPlatform == TargetPlatform.linux)) {
        return await _signInDesktop();
      }

      // Mobile / Web flow
      final account = await _googleSignIn.signIn();
      return account;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      return null;
    }
  }

  /// Flujo específico para Desktop usando Loopback con servidor HTTP manual
  Future<GoogleSignInAccount?> _signInDesktop() async {
    try {
      // final clientId = ClientId(_clientId);
      final scopes = [
        'email',
        'profile',
        'https://www.googleapis.com/auth/drive.file',
      ];

      // 1. Iniciar servidor local efímero
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      final redirectUri = 'http://localhost:$port';

      debugPrint('Listening on $redirectUri');

      // 2. Construir URL de autorización
      final authUrl = Uri.parse('https://accounts.google.com/o/oauth2/v2/auth?'
          'scope=${scopes.join('%20')}&'
          'response_type=code&'
          'redirect_uri=$redirectUri&'
          'client_id=$_clientId');

      // 3. Abrir navegador
      if (!await launchUrl(authUrl, mode: LaunchMode.externalApplication)) {
        throw 'Could not launch $authUrl';
      }

      // 4. Esperar respuesta (Code)
      String? code;
      await for (final request in server) {
        final codeParam = request.uri.queryParameters['code'];
        if (codeParam != null) {
          code = codeParam;
          // Responder al navegador con HTML simple
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.html
            ..write('''
              <html>
              <head><title>Life OS Finance</title></head>
              <body style="background-color: #121212; color: #ffffff; font-family: sans-serif; text-align: center; padding-top: 50px;">
                <h1>¡Autenticación Exitosa!</h1>
                <p>Ya puedes cerrar esta ventana y volver a la aplicación.</p>
                <script>window.close();</script>
              </body>
              </html>
            ''');
          await request.response.close();
          break; // Salir del loop
        } else {
          request.response
            ..statusCode = HttpStatus.badRequest
            ..write('No code found');
          await request.response.close();
        }
      }
      await server.close();

      if (code == null) {
        throw 'No auth code received';
      }

      // 5. Canjear código por tokens (usando googleapis_auth manualmente o clientViaUserConsent modificado)
      // Como clientViaUserConsent no expone el Client fácilmente si ya hicimos el flow manual,
      // usaremos clientViaUserConsent pero con un prompt que YA se hizo.
      // O MEJOR: Usamos clientViaUserConsent directo QUE FUNCIONA SI SE CONFIGURA BIEN.
      // El error 500 anterior sugiere que clientViaUserConsent falló en su handler interno.
      // Vamos a reintentar clientViaUserConsent con parámetros básicos, a veces el loopback falla por puertos ocupados.

      // REVISIÓN: La librería `googleapis_auth` ya hace lo del servidor loopback internamente.
      // Si falló con 500, es posible que el callback `urlLauncher` haya tenido problemas o el puerto.
      // Vamos a usar el método manual completo para garantizar el control.

      // Intercambio manual de Token (usando http básico)
      final client = http.Client();
      final tokenResponse = await client.post(
        Uri.parse('https://oauth2.googleapis.com/token'),
        body: {
          'code': code,
          'client_id': _clientId,
          'client_secret': _clientSecret, // Required for confidential clients
          'redirect_uri': redirectUri, // Debe coincidir EXACTAMENTE
          'grant_type': 'authorization_code',
        },
      );

      final tokenData = jsonDecode(tokenResponse.body);
      final accessToken = tokenData['access_token'];

      if (accessToken == null) throw 'Failed to get access token';

      // 6. Obtener info de usuario con el token
      final userResponse = await client.get(
        Uri.parse('https://www.googleapis.com/oauth2/v2/userinfo'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      final userData = jsonDecode(userResponse.body);

      debugPrint('User Data: $userData');

      return _DesktopGoogleUser(
        displayName: userData['name'],
        email: userData['email'],
        photoUrl: userData['picture'],
        id: userData['id'],
      ) as GoogleSignInAccount;
    } catch (e) {
      debugPrint('Desktop Auth Error: $e');
      return null;
    }
  }

  /// Cierra la sesión
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Google Sign-Out Error: $e');
    }
  }
}

// Hack para compatibilidad con GoogleSignInAccount en Desktop
class _DesktopGoogleUser implements GoogleSignInAccount {
  @override
  final String? displayName;
  @override
  final String email;
  @override
  final String? photoUrl;
  @override
  final String id;

  _DesktopGoogleUser({
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.id,
  });

  @override
  Future<GoogleSignInAuthentication> get authentication =>
      throw UnimplementedError();

  @override
  Future<Map<String, String>> get authHeaders => throw UnimplementedError();

  @override
  Future<void> clearAuthCache() async {}

  @override
  String? get serverAuthCode => null;
}
