import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'i_security_service.dart';

class SecurityServiceImpl implements ISecurityService {
  final FlutterSecureStorage secureStorage;
  static const String _keyPath = 'master_encryption_key';

  Key? _key;

  SecurityServiceImpl({required this.secureStorage});

  @override
  Future<void> init() async {
    String? base64Key = await secureStorage.read(key: _keyPath);

    if (base64Key == null) {
      // Generar una nueva llave de 32 bytes para AES-256
      final newKey = Key.fromSecureRandom(32);
      await secureStorage.write(key: _keyPath, value: newKey.base64);
      _key = newKey;
    } else {
      _key = Key.fromBase64(base64Key);
    }
  }

  @override
  Future<String> encrypt(String plainText) async {
    if (_key == null) await init();

    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(_key!, mode: AESMode.cbc));

    final encrypted = encrypter.encrypt(plainText, iv: iv);

    // Guardamos IV + ":" + Ciphertext en Base64
    return "${iv.base64}:${encrypted.base64}";
  }

  @override
  String encryptSync(String plainText) {
    if (_key == null) throw Exception('SecurityService not initialized');

    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(_key!, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: iv);

    return "${iv.base64}:${encrypted.base64}";
  }

  @override
  Future<String> decrypt(String encryptedText) async {
    if (_key == null) await init();
    return decryptSync(encryptedText);
  }

  @override
  String decryptSync(String encryptedText) {
    if (_key == null) throw Exception('SecurityService not initialized');

    try {
      final parts = encryptedText.split(':');
      if (parts.length != 2) return plainTextFallback(encryptedText);

      final iv = IV.fromBase64(parts[0]);
      final ciphertext = parts[1];

      final encrypter = Encrypter(AES(_key!, mode: AESMode.cbc));
      return encrypter.decrypt(Encrypted.fromBase64(ciphertext), iv: iv);
    } catch (e) {
      return encryptedText;
    }
  }

  // Helper por si el dato no estaba encriptado (migración suave)
  String plainTextFallback(String text) => text;
}
