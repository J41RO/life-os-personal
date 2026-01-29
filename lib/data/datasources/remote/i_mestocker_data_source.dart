abstract class IMeStockerDataSource {
  /// Valida si el usuario es elegible como Founder (Cupo < 100)
  /// y registra la máquina.
  ///
  /// [email] Correo de Google.
  /// [machineId] ID único del dispositivo.
  ///
  /// Retorna `true` si es Founder (registrado o ya existente).
  /// Retorna `false` si se acabaron los cupos (Founder > 100).
  /// Lanza [ServerException] si falla la conexión.
  Future<bool> validateAndRegisterFounder({
    required String email,
    required String machineId,
    required String name,
  });
}
