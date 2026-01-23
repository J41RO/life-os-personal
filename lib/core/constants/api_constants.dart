import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  static String get baseUrl {
    if (kReleaseMode) {
      return 'https://mestocker-core-api-production.up.railway.app/api/v1';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3001/api/v1';
    }
    return 'http://localhost:3001/api/v1';
  }

  static const String checkUpdateEndpoint = '/updates/check';
  static const String registerDeviceEndpoint = '/devices/register';
}
