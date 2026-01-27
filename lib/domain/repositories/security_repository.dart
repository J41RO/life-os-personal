import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';

abstract class SecurityRepository {
  /// Checks if a PIN is already set by the user.
  Future<Either<Failure, bool>> isPinSet();

  /// Sets a new PIN for the user.
  /// securely stores the hashed PIN.
  Future<Either<Failure, void>> setPin(String pin);

  /// Verifies if the entered PIN matches the stored one.
  Future<Either<Failure, bool>> verifyPin(String pin);

  /// Authenticates the user using biometric authentication (face, fingerprint).
  /// Returns true if successful, false if cancelled or failed.
  Future<Either<Failure, bool>> authenticateWithBiometrics();

  /// Clear all security settings (e.g. on logout or reset).
  Future<Either<Failure, void>> clearSecurity();
}
