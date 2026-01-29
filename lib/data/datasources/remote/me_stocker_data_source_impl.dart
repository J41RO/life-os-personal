import 'package:life_os_finance/data/datasources/remote/i_mestocker_data_source.dart';

class MeStockerDataSourceImpl implements IMeStockerDataSource {
  @override
  Future<bool> validateAndRegisterFounder({
    required String email,
    required String machineId,
    required String name,
  }) async {
    // Simulamos la validación del programa Founder.
    // Como estamos en fase inicial y el usuario es el Founder, retornamos true.
    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Simulamos latencia
    return true;
  }
}
