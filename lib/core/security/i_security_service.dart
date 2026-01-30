abstract class ISecurityService {
  /// Encripta un string sensible usando AES-256.
  Future<String> encrypt(String plainText);

  /// Desencripta un string cifrado.
  Future<String> decrypt(String encryptedText);

  /// Inicializa el servicio (recupera o genera la llave maestra).
  Future<void> init();

  /// Versión síncrona de encriptación (requiere init previo).
  String encryptSync(String plainText);

  /// Versión síncrona de desencriptación (requiere init previo).
  String decryptSync(String encryptedText);
}
