import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/security_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/security/encryption_service.dart';

class SecurityRepositoryImpl implements SecurityRepository {
  final LocalAuthentication localAuth;
  final SharedPreferences sharedPreferences;
  final EncryptionService encryptionService;

  SecurityRepositoryImpl({
    required this.localAuth,
    required this.sharedPreferences,
    required this.encryptionService,
  });

  static const _prefPinKey = 'user_security_pin';

  @override
  Future<Either<Failure, bool>> isPinSet() async {
    try {
      final pin = sharedPreferences.getString(_prefPinKey);
      return Right(pin != null && pin.isNotEmpty);
    } catch (e) {
      return const Left(CacheFailure('Error checking PIN status'));
    }
  }

  @override
  Future<Either<Failure, void>> setPin(String pin) async {
    try {
      // Initialize encryption key if not ready
      await encryptionService.init();

      final encryptedPin = encryptionService.encrypt(pin);
      await sharedPreferences.setString(_prefPinKey, encryptedPin);

      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure('Error setting PIN'));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPin(String pin) async {
    try {
      final storedPinRaw = sharedPreferences.getString(_prefPinKey);

      if (storedPinRaw == null) {
        return const Right(false);
      }

      await encryptionService.init();

      // Check format: AES usually is "IV_BASE64:CIPHER_BASE64"
      if (storedPinRaw.contains(':')) {
        // --- AES MODE ---
        try {
          final decrypted = encryptionService.decrypt(storedPinRaw);
          return Right(decrypted == pin);
        } catch (e) {
          // Decryption failed? Maybe wrong key?
          // Hard fail or return false.
          return const Right(false);
        }
      } else {
        // --- LEGACY BASE64 MODE (Migration) ---
        try {
          final decodedBytes = base64.decode(storedPinRaw);
          final storedPin = utf8.decode(decodedBytes);

          if (storedPin == pin) {
            // AUTH SUCCESS!
            // >>> AUTO MIGRATE TO AES <<<
            await setPin(pin);
            return const Right(true);
          } else {
            return const Right(false);
          }
        } catch (_) {
          // Not valid Base64 either?
          return const Right(false);
        }
      }
    } catch (e) {
      return const Left(CacheFailure('Error verifying PIN'));
    }
  }

  @override
  Future<Either<Failure, bool>> authenticateWithBiometrics() async {
    try {
      final bool canCheckBiometrics = await localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await localAuth.isDeviceSupported();

      if (!canCheckBiometrics || !isDeviceSupported) {
        return const Right(false);
      }

      final didAuthenticate = await localAuth.authenticate(
        localizedReason: 'Por favor autentícate para acceder a MisFinanzas',
      );
      return Right(didAuthenticate);
    } catch (e) {
      return const Right(false);
    }
  }

  @override
  Future<Either<Failure, void>> clearSecurity() async {
    try {
      await sharedPreferences.remove(_prefPinKey);
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure('Error clearing security'));
    }
  }
}
