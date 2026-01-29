abstract class IDeviceDataSource {
  /// Obtiene el identificador único de la máquina (Machine ID).
  /// Esto se usará para vincular la licencia "Founder".
  Future<String> getMachineId();
}
