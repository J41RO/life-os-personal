import 'dart:convert';
import 'dart:math';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:encrypt/encrypt.dart' as encrypt_lib;
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

class EncryptionService {
  final FlutterSecureStorage _secureStorage;
  static const _keyStorageKey = 'aes_master_key';

  encrypt_lib.Key? _key;

  EncryptionService(this._secureStorage);

  Future<void> init() async {
    String? encodedKey = await _secureStorage.read(key: _keyStorageKey);

    if (encodedKey == null) {
      final keyBytes =
          List<int>.generate(32, (i) => Random.secure().nextInt(256));
      encodedKey = base64Url.encode(keyBytes);
      await _secureStorage.write(key: _keyStorageKey, value: encodedKey);
    }

    _key = encrypt_lib.Key.fromBase64(encodedKey);
  }

  // --- String Encryption (Master Key) ---

  String encrypt(String plainText) {
    if (_key == null) throw Exception('EncryptionService not initialized');

    final iv = encrypt_lib.IV.fromLength(16);
    final encrypter = encrypt_lib.Encrypter(encrypt_lib.AES(_key!));

    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  String decrypt(String encryptedFull) {
    if (_key == null) throw Exception('EncryptionService not initialized');

    try {
      final parts = encryptedFull.split(':');
      if (parts.length != 2) throw Exception('Invalid encrypted format');

      final iv = encrypt_lib.IV.fromBase64(parts[0]);
      final encrypted = encrypt_lib.Encrypted.fromBase64(parts[1]);

      final encrypter = encrypt_lib.Encrypter(encrypt_lib.AES(_key!));
      return encrypter.decrypt(encrypted, iv: iv);
    } catch (e) {
      throw Exception('Decryption failed: $e');
    }
  }

  // --- File Encryption (Password Based) ---

  Future<File> encryptFile(File file, String password) async {
    final bytes = await file.readAsBytes();
    final iv = encrypt_lib.IV.fromLength(16);
    final salt = List<int>.generate(16, (i) => Random.secure().nextInt(256));

    // Key Derivation: SHA256(Pass + Salt)
    final key = _deriveKey(password, salt);
    final encrypter = encrypt_lib.Encrypter(encrypt_lib.AES(key));

    final encrypted = encrypter.encryptBytes(bytes, iv: iv);

    final tempDir = await getTemporaryDirectory();
    final outFile = File('${tempDir.path}/${file.uri.pathSegments.last}.aes');

    // Format: Salt(16) + IV(16) + Bytes
    final allBytes = [...salt, ...iv.bytes, ...encrypted.bytes];
    await outFile.writeAsBytes(Uint8List.fromList(allBytes));
    return outFile;
  }

  Future<File> decryptFile(File file, String password) async {
    final allBytes = await file.readAsBytes();

    if (allBytes.length < 32) {
      throw Exception('Invalid encrypted file format (too short)');
    }

    // Extract Salt (first 16)
    final salt = allBytes.sublist(0, 16);
    // Extract IV (next 16)
    final ivBytes = allBytes.sublist(16, 32);
    final iv = encrypt_lib.IV(Uint8List.fromList(ivBytes));
    // Extract Cipher
    final encryptedBytes = allBytes.sublist(32);

    final key = _deriveKey(password, salt);
    final encrypter = encrypt_lib.Encrypter(encrypt_lib.AES(key));

    final decryptedBytes = encrypter
        .decryptBytes(encrypt_lib.Encrypted(Uint8List.fromList(encryptedBytes)), iv: iv);

    final tempDir = await getTemporaryDirectory();
    final fileName = file.uri.pathSegments.last.endsWith('.aes')
        ? file.uri.pathSegments.last.replaceAll('.aes', '')
        : '${file.uri.pathSegments.last}.decrypted';

    final outFile = File('${tempDir.path}/$fileName');

    await outFile.writeAsBytes(decryptedBytes);
    return outFile;
  }

  encrypt_lib.Key _deriveKey(String password, List<int> salt) {
    // Simple KDF: SHA256(password + salt)
    final digest = sha256.convert(utf8.encode(password) + salt);
    return encrypt_lib.Key(Uint8List.fromList(digest.bytes));
  }
}