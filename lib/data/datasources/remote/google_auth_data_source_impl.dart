import 'dart:convert';
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart'
    as all_platforms;
import 'package:http/http.dart' as http;
import 'package:life_os_finance/core/error/exceptions.dart';
import 'package:life_os_finance/data/datasources/remote/i_google_auth_data_source.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class GoogleAuthDataSourceImpl implements IGoogleAuthDataSource {
  final all_platforms.GoogleSignIn googleSignIn;
  final http.Client httpClient;
  final FlutterSecureStorage secureStorage;
  String? _cachedToken;

  GoogleAuthDataSourceImpl({
    all_platforms.GoogleSignIn? googleSignIn,
    http.Client? httpClient,
    this.secureStorage = const FlutterSecureStorage(),
  }) : googleSignIn =
           googleSignIn ??
           all_platforms.GoogleSignIn(
             params: const all_platforms.GoogleSignInParams(
               clientId:
                   '122286459611-jpj6uagb01dcajucie6e61d1vbtrupic.apps.googleusercontent.com',
               clientSecret: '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',
               scopes: [
                 'https://www.googleapis.com/auth/userinfo.email',
                 'https://www.googleapis.com/auth/userinfo.profile',
                 'https://www.googleapis.com/auth/drive.file',
                 'https://www.googleapis.com/auth/drive.appdata',
               ],
               redirectPort: 8080,
             ),
           ),
       httpClient = httpClient ?? http.Client();

  @override
  Future<UserProfile> signIn() async {
    try {
      final credentials = await googleSignIn.signInOnline();

      if (credentials == null || credentials.accessToken.isEmpty) {
        throw ServerException();
      }

      _cachedToken = credentials.accessToken;
      await secureStorage.write(
        key: 'google_access_token',
        value: _cachedToken,
      );

      final response = await httpClient.get(
        Uri.parse('https://www.googleapis.com/oauth2/v1/userinfo?alt=json'),
        headers: {'Authorization': 'Bearer ${credentials.accessToken}'},
      );

      if (response.statusCode != 200) {
        throw ServerException();
      }

      final userData = json.decode(response.body);

      return UserProfile(
        id: userData['id'] ?? '',
        googleId: userData['id'] ?? '',
        email: userData['email'] ?? '',
        name: userData['name'] ?? 'No Name',
        currency: 'USD',
        privacyLevel: PrivacyLevel.private,
      );
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<void> signOut() async {
    _cachedToken = null;
    await secureStorage.delete(key: 'google_access_token');
    await googleSignIn.signOut();
  }

  @override
  Future<String?> getAccessToken() async {
    if (_cachedToken != null) return _cachedToken;
    _cachedToken = await secureStorage.read(key: 'google_access_token');
    return _cachedToken;
  }
}
