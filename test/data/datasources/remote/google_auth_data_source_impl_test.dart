import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart'
    as all_platforms;
import 'package:http/http.dart' as http;
import 'package:life_os_finance/data/datasources/remote/google_auth_data_source_impl.dart';
import 'package:life_os_finance/core/error/exceptions.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'google_auth_data_source_impl_test.mocks.dart';

@GenerateMocks([
  all_platforms.GoogleSignIn,
  all_platforms.GoogleSignInCredentials,
  http.Client,
  FlutterSecureStorage,
])
void main() {
  late GoogleAuthDataSourceImpl dataSource;
  late MockGoogleSignIn mockGoogleSignIn;
  late MockGoogleSignInCredentials mockCredentials;
  late MockClient mockHttpClient;
  late MockFlutterSecureStorage mockSecureStorage;

  setUp(() {
    mockGoogleSignIn = MockGoogleSignIn();
    mockHttpClient = MockClient();
    mockSecureStorage = MockFlutterSecureStorage();
    dataSource = GoogleAuthDataSourceImpl(
      googleSignIn: mockGoogleSignIn,
      httpClient: mockHttpClient,
      secureStorage: mockSecureStorage,
    );
    mockCredentials = MockGoogleSignInCredentials();

    // Default mock behavior for secure storage
    when(
      mockSecureStorage.write(key: anyNamed('key'), value: anyNamed('value')),
    ).thenAnswer((_) async => {});
  });

  group('signIn', () {
    test(
      'should return UserProfile when Google Sign In is successful',
      () async {
        // arrange
        when(
          mockGoogleSignIn.signInOnline(),
        ).thenAnswer((_) async => mockCredentials);
        when(mockCredentials.accessToken).thenReturn('test_token');

        when(mockHttpClient.get(any, headers: anyNamed('headers'))).thenAnswer(
          (_) async => http.Response(
            '{"id": "123", "email": "test@gmail.com", "name": "Test User"}',
            200,
          ),
        );

        // act
        final result = await dataSource.signIn();

        // assert
        expect(result.email, 'test@gmail.com');
        expect(result.googleId, '123');
        verify(mockGoogleSignIn.signInOnline());
        verify(mockHttpClient.get(any, headers: anyNamed('headers')));
      },
    );

    test(
      'should throw ServerException when Google Sign In returns null',
      () async {
        // arrange
        when(mockGoogleSignIn.signInOnline()).thenAnswer((_) async => null);
        // act
        final call = dataSource.signIn;
        // assert
        expect(() => call(), throwsA(isA<ServerException>()));
      },
    );
  });
}
