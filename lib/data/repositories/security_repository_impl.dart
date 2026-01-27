import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/security_repository.dart';

import 'package:shared_preferences/shared_preferences.dart';

class SecurityRepositoryImpl implements SecurityRepository {
  final FlutterSecureStorage secureStorage;
  final LocalAuthentication localAuth;
  final SharedPreferences sharedPreferences;

  SecurityRepositoryImpl({
    required this.secureStorage,
    required this.localAuth,
    required this.sharedPreferences,
  });

  static const _pinKey = 'user_pin';

  // Fallback key for SharedPreferences
  static const _prefPinKey = 'fallback_user_pin';

  @override
  Future<Either<Failure, bool>> isPinSet() async {
    try {
      final pin = await secureStorage.read(key: _pinKey);
      return Right(pin != null && pin.isNotEmpty);
    } catch (e) {
      if (e.toString().contains('MissingPluginException') ||
          e.toString().contains('Unregistered')) {
        // SECURITY: Native plugin failed, using SharedPreferences fallback.
        final pin = sharedPreferences.getString(_prefPinKey);
        return Right(pin != null && pin.isNotEmpty);
      }
      return const Left(CacheFailure('Error checking PIN status'));
    }
  }

  @override
  Future<Either<Failure, void>> setPin(String pin) async {
    try {
      // In a real app, hash this before storing. For MVP, store as is but in SecureStorage.
      await secureStorage.write(key: _pinKey, value: pin);
      return const Right(null);
    } catch (e) {
      if (e.toString().contains('MissingPluginException') ||
          e.toString().contains('Unregistered')) {
        await sharedPreferences.setString(_prefPinKey, pin);
        return const Right(null);
      }
      return const Left(CacheFailure('Error setting PIN'));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPin(String pin) async {
    try {
      final storedPin = await secureStorage.read(key: _pinKey);
      if (storedPin == null) {
        // Check fallback
        final fallbackPin = sharedPreferences.getString(_prefPinKey);
        if (fallbackPin != null) return Right(fallbackPin == pin);
        return const Right(false);
      }
      return Right(storedPin == pin);
    } catch (e) {
      if (e.toString().contains('MissingPluginException') ||
          e.toString().contains('Unregistered')) {
        final fallbackPin = sharedPreferences.getString(_prefPinKey);
        return Right(fallbackPin == pin);
      }
      return const Left(CacheFailure('Error verifying PIN'));
    }
  }

  @override
  Future<Either<Failure, bool>> authenticateWithBiometrics() async {
    try {
      final isAvailable = await localAuth.canCheckBiometrics;
      if (!isAvailable) {
        return const Right(false);
      }

      final didAuthenticate = await localAuth.authenticate(
        localizedReason: 'Por favor autentícate para acceder a MisFinanzas',
        biometricOnly: true,
      );
      return Right(didAuthenticate);
    } catch (e) {
      // Biometrics just fail securely if plugin is missing
      return const Right(false);
    }
  }

  @override
  Future<Either<Failure, void>> clearSecurity() async {
    try {
      await secureStorage.delete(key: _pinKey);
      return const Right(null);
    } catch (e) {
      // Also clear fallback
      await sharedPreferences.remove(_prefPinKey);
      return const Left(CacheFailure('Error clearing security'));
    }
  }
}
