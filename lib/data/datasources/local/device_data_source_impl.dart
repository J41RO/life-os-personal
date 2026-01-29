import 'package:device_info_plus/device_info_plus.dart';
import 'package:life_os_finance/data/datasources/local/i_device_data_source.dart';
import 'dart:io';

class DeviceDataSourceImpl implements IDeviceDataSource {
  final DeviceInfoPlugin deviceInfo;

  DeviceDataSourceImpl(this.deviceInfo);

  @override
  Future<String> getMachineId() async {
    if (Platform.isWindows) {
      final windowsInfo = await deviceInfo.windowsInfo;
      return windowsInfo.deviceId; // Unique ID for Windows
    }
    // Fallback or other platforms
    return 'unknown_device';
  }
}
