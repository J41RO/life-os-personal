import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:life_os_finance/core/security/security_service_impl.dart';

@GenerateMocks([FlutterSecureStorage])
import 'security_service_test.mocks.dart';

void main() {
  late SecurityServiceImpl securityService;
  late MockFlutterSecureStorage mockSecureStorage;

  setUp(() {
    mockSecureStorage = MockFlutterSecureStorage();
    securityService = SecurityServiceImpl(secureStorage: mockSecureStorage);
  });

  group('SecurityService', () {
    test('should generate and save a key if it does not exist', () async {
      // Arrange
      when(
        mockSecureStorage.read(key: anyNamed('key')),
      ).thenAnswer((_) async => null);
      when(
        mockSecureStorage.write(key: anyNamed('key'), value: anyNamed('value')),
      ).thenAnswer((_) async => {});

      // Act
      await securityService.init();

      // Assert
      verify(mockSecureStorage.read(key: 'master_encryption_key')).called(1);
      verify(
        mockSecureStorage.write(
          key: 'master_encryption_key',
          value: anyNamed('value'),
        ),
      ).called(1);
    });

    test('should encrypt and decrypt correctly', () async {
      // Arrange
      const plainText = 'Secret Data';
      // Key de 32 bytes en Base64 (44 caracteres)
      const base64Key = 'm9H8yL6bN7xPvRzT2kL5mN8qR7vS9tU0vW1xY2z3a4s=';
      when(
        mockSecureStorage.read(key: 'master_encryption_key'),
      ).thenAnswer((_) async => base64Key);

      await securityService.init();

      // Act
      final encrypted = await securityService.encrypt(plainText);
      final decrypted = await securityService.decrypt(encrypted);

      // Assert
      expect(encrypted, contains(':')); // IV:Ciphertext
      expect(decrypted, equals(plainText));
      expect(encrypted, isNot(equals(plainText)));
    });

    test('should encryptSync and decryptSync correctly after init', () async {
      // Arrange
      const plainText = 'Sync Secret';
      const base64Key = 'm9H8yL6bN7xPvRzT2kL5mN8qR7vS9tU0vW1xY2z3a4s=';
      when(
        mockSecureStorage.read(key: 'master_encryption_key'),
      ).thenAnswer((_) async => base64Key);

      await securityService.init();

      // Act
      final encrypted = securityService.encryptSync(plainText);
      final decrypted = securityService.decryptSync(encrypted);

      // Assert
      expect(decrypted, equals(plainText));
    });

    test('should return original text if decryption fails', () async {
      // Arrange
      const base64Key = 'm9H8yL6bN7xPvRzT2kL5mN8qR7vS9tU0vW1xY2z3a4s=';
      when(
        mockSecureStorage.read(key: 'master_encryption_key'),
      ).thenAnswer((_) async => base64Key);
      await securityService.init();

      // Act
      const invalidData = 'not_encrypted_data';
      final result = securityService.decryptSync(invalidData);

      // Assert
      expect(result, equals(invalidData));
    });
  });
}
