import 'dart:io';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;

import 'package:path_provider/path_provider.dart';
import 'package:pointycastle/export.dart';

class EncryptionService {
  EncryptionService();

  /// Derives a 32-byte key from a password using PBKDF2 with HMAC-SHA256.
  Uint8List _deriveKey(String password, Uint8List salt) {
    // PBKDF2 with HMAC-SHA256, 10000 iterations, 32 bytes output (256 bits)
    final params = Pbkdf2Parameters(salt, 10000, 32);
    final kdf = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))..init(params);
    return kdf.process(Uint8List.fromList(password.codeUnits));
  }

  /// Generates a secure random salt of length [length].
  Uint8List _generateRandomBytes(int length) {
    final random = encrypt.SecureRandom(length);
    return random.bytes;
  }

  /// Encrypts a file using AES-256 and a password-derived key.
  /// Format: SALT (16) || IV (16) || Encrypted Content
  Future<File> encryptFile(File file, String password) async {
    // 1. Generate Salt (16 bytes) & IV (16 bytes)
    final salt = _generateRandomBytes(16);
    final iv = encrypt.IV.fromSecureRandom(16);

    // 2. Derive Key
    final keyBytes = _deriveKey(password, salt);
    final key = encrypt.Key(keyBytes);

    // 3. Encrypt
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final fileBytes = await file.readAsBytes();
    final encrypted = encrypter.encryptBytes(fileBytes, iv: iv);

    // 4. Save (Salt + IV + Data)
    final dir = await getTemporaryDirectory();
    final encryptedFile = File('${dir.path}/${file.uri.pathSegments.last}.aes');

    final combined = [
      ...salt,
      ...iv.bytes,
      ...encrypted.bytes,
    ];

    await encryptedFile.writeAsBytes(combined);
    return encryptedFile;
  }

  /// Decrypts an .aes file using the provided password.
  /// Expects format: SALT (16) || IV (16) || Encrypted Content
  Future<File> decryptFile(File encryptedFile, String password) async {
    final fileBytes = await encryptedFile.readAsBytes();

    if (fileBytes.length < 32) {
      throw Exception('Invalid file format: too short');
    }

    // 1. Extract Salt & IV
    final salt = fileBytes.sublist(0, 16);
    final ivBytes = fileBytes.sublist(16, 32);
    final iv = encrypt.IV(ivBytes);

    // 2. Derive Key (same password + extracted salt = same key)
    final keyBytes = _deriveKey(password, salt);
    final key = encrypt.Key(keyBytes);

    // 3. Decrypt
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encryptedData = fileBytes.sublist(32);

    try {
      final decryptedBytes = encrypter.decryptBytes(
        encrypt.Encrypted(encryptedData),
        iv: iv,
      );

      // 4. Save
      final dir = await getTemporaryDirectory();
      // Remove .aes extension
      final originalName =
          encryptedFile.uri.pathSegments.last.replaceAll('.aes', '');
      final decryptedFile = File('${dir.path}/$originalName');

      await decryptedFile.writeAsBytes(decryptedBytes);
      return decryptedFile;
    } catch (e) {
      throw Exception('Decryption failed: Invalid password or corrupted file.');
    }
  }
}
