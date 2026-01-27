import '../config/api_config.dart';

class ApiConstants {
  static String get baseUrl {
    return '${ApiConfig.baseUrl}/api/${ApiConfig.apiVersion}';
  }

  static const String checkUpdateEndpoint = '/updates/check';
  static const String registerDeviceEndpoint = '/devices/register';
}
