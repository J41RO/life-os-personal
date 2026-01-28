import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../config/api_config.dart';

class TelemetryService {
  static const String _kDeviceIdKey = 'telemetry_device_id';
  static const String _kTelemetryEnabledKey = 'telemetry_enabled';

  final Dio _dio;
  final SharedPreferences _prefs;

  String? _deviceId;
  bool _isInitialized = false;

  TelemetryService({
    required Dio dio,
    required SharedPreferences prefs,
  })  : _dio = dio,
        _prefs = prefs;

  Future<void> init() async {
    if (_isInitialized) return;

    // 1. Load or Generate Device ID
    _deviceId = _prefs.getString(_kDeviceIdKey);
    if (_deviceId == null) {
      _deviceId = const Uuid().v4();
      await _prefs.setString(_kDeviceIdKey, _deviceId!);
    }

    _isInitialized = true;
  }

  bool get isTelemetryEnabled => _prefs.getBool(_kTelemetryEnabledKey) ?? true;

  Future<void> setTelemetryEnabled(bool enabled) async {
    await _prefs.setBool(_kTelemetryEnabledKey, enabled);
  }

  /// Track app session start
  Future<void> trackSession() async {
    if (!isTelemetryEnabled) return;
    if (!_isInitialized) await init();

    try {
      final packageInfo = await PackageInfo.fromPlatform();

      final payload = {
        'device_id': _deviceId,
        'platform': Platform.operatingSystem,
        'os_version': Platform.operatingSystemVersion,
        'app_version': packageInfo.version,
        'build_number': packageInfo.buildNumber,
        'timestamp': DateTime.now().toIso8601String(),
        'is_debug': kDebugMode,
      };

      // Fire and forget
      _dio
          .post('${ApiConfig.telemetryUrl}/session', data: payload)
          .then((_) {}, onError: (_) {});
      debugPrint('[Telemetry] Session tracked: ${jsonEncode(payload)}');
    } catch (e) {
      debugPrint('[Telemetry] Failed to track session: $e');
    }
  }

  /// Track handled or unhandled errors
  Future<void> trackError(dynamic error, StackTrace? stackTrace) async {
    if (!isTelemetryEnabled) return;
    if (!_isInitialized) await init();

    try {
      final sanitizedMessage = _sanitizeMessage(error.toString());
      final sanitizedStack = _sanitizeMessage(stackTrace?.toString() ?? '');

      final payload = {
        'device_id': _deviceId,
        'platform': Platform.operatingSystem,
        'timestamp': DateTime.now().toIso8601String(),
        'error_type': error.runtimeType.toString(),
        'message': sanitizedMessage,
        'stack_trace': sanitizedStack,
      };

      _dio
          .post('${ApiConfig.telemetryUrl}/error', data: payload)
          .then((_) {}, onError: (_) {});
      debugPrint('[Telemetry] Error tracked: ${payload['message']}');
    } catch (e) {
      debugPrint('[Telemetry] Failed to track error: $e');
    }
  }

  /// Sanitizes messages to remove potential PII/Financial data
  /// Strategy: Replace any sequence of 4 or more digits with [REDACTED]
  String _sanitizeMessage(String input) {
    // Regex for 4+ digits: \d{4,}
    return input.replaceAll(RegExp(r'\d{4,}'), '[REDACTED]');
  }
}
