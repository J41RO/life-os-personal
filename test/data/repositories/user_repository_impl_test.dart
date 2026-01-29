import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/data/datasources/local/i_user_local_data_source.dart';
import 'package:life_os_finance/data/datasources/remote/i_google_auth_data_source.dart';
import 'package:life_os_finance/data/datasources/local/i_device_data_source.dart';
import 'package:life_os_finance/data/datasources/remote/i_mestocker_data_source.dart';
import 'package:life_os_finance/data/repositories/user_repository_impl.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'user_repository_impl_test.mocks.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

@GenerateMocks([
  IUserLocalDataSource,
  IGoogleAuthDataSource,
  IDeviceDataSource,
  IMeStockerDataSource,
  SharedPreferences,
  FlutterSecureStorage,
])
void main() {
  late UserRepositoryImpl repository;
  late MockIUserLocalDataSource mockLocalDataSource;
  late MockIGoogleAuthDataSource mockGoogleAuthDataSource;
  late MockIDeviceDataSource mockDeviceDataSource;
  late MockIMeStockerDataSource mockMeStockerDataSource;
  late MockSharedPreferences mockSharedPreferences;
  late MockFlutterSecureStorage mockSecureStorage;

  setUp(() {
    mockLocalDataSource = MockIUserLocalDataSource();
    mockGoogleAuthDataSource = MockIGoogleAuthDataSource();
    mockDeviceDataSource = MockIDeviceDataSource();
    mockMeStockerDataSource = MockIMeStockerDataSource();
    mockSharedPreferences = MockSharedPreferences();
    mockSecureStorage = MockFlutterSecureStorage();

    repository = UserRepositoryImpl(
      localDataSource: mockLocalDataSource,
      googleAuthDataSource: mockGoogleAuthDataSource,
      deviceDataSource: mockDeviceDataSource,
      meStockerDataSource: mockMeStockerDataSource,
      sharedPreferences: mockSharedPreferences,
      secureStorage: mockSecureStorage,
    );
  });

  const tUserProfile = UserProfile(
    id: '1',
    name: 'Test',
    currency: 'USD',
    privacyLevel: PrivacyLevel.private,
  );

  test('should return local user if exists', () async {
    // arrange
    when(mockLocalDataSource.getUser()).thenAnswer((_) async => tUserProfile);
    // act
    final result = await repository.getUser();
    // assert
    expect(result, const Right(tUserProfile));
    verify(mockLocalDataSource.getUser());
  });

  test(
    'should sign in, get machine id, validate founder and save user',
    () async {
      // arrange
      const partialUser = UserProfile(
        id: '1',
        name: 'Test',
        currency: 'USD',
        privacyLevel: PrivacyLevel.private,
        email: 'test@gmail.com',
        googleId: 'g123',
      );

      when(
        mockGoogleAuthDataSource.signIn(),
      ).thenAnswer((_) async => partialUser);
      when(
        mockDeviceDataSource.getMachineId(),
      ).thenAnswer((_) async => 'machine123');
      when(
        mockMeStockerDataSource.validateAndRegisterFounder(
          email: 'test@gmail.com',
          machineId: 'machine123',
          name: 'Test',
        ),
      ).thenAnswer((_) async => true);

      // act
      final result = await repository.signInAndRegisterFounder();

      // assert
      expect(result.isRight(), true);
      result.fold((l) => fail('Should not fail'), (user) {
        expect(user.isFounder, true);
        expect(user.email, 'test@gmail.com');
      });

      verify(
        mockLocalDataSource.cacheUser(
          argThat(
            predicate<UserProfile>(
              (user) => user.isFounder == true && user.id == '1',
            ),
          ),
        ),
      );
    },
  );

  group('Security Methods', () {
    test('verifyPin should return true if stored pin matches', () async {
      // arrange
      when(
        mockSecureStorage.read(key: 'user_pin_1'),
      ).thenAnswer((_) async => '1234');
      // act
      final result = await repository.verifyPin('1', '1234');
      // assert
      expect(result, const Right(true));
    });

    test(
      'verifyPin should return false if stored pin does not match',
      () async {
        // arrange
        when(
          mockSecureStorage.read(key: 'user_pin_1'),
        ).thenAnswer((_) async => '1234');
        // act
        final result = await repository.verifyPin('1', '4321');
        // assert
        expect(result, const Right(false));
      },
    );

    test(
      'getInactivityTimeout should return stored value or default to 5',
      () async {
        // Default case
        when(
          mockSharedPreferences.getInt('inactivity_timeout_minutes'),
        ).thenReturn(null);
        expect(await repository.getInactivityTimeout(), 5);

        // Stored value case
        when(
          mockSharedPreferences.getInt('inactivity_timeout_minutes'),
        ).thenReturn(10);
        expect(await repository.getInactivityTimeout(), 10);
      },
    );

    test('setInactivityTimeout should call sharedPreferences.setInt', () async {
      // arrange
      when(
        mockSharedPreferences.setInt(any, any),
      ).thenAnswer((_) async => true);
      // act
      await repository.setInactivityTimeout(15);
      // assert
      verify(mockSharedPreferences.setInt('inactivity_timeout_minutes', 15));
    });
  });
}
