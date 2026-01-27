import 'package:dio/dio.dart';
import '../config/api_config.dart';

class FoundersService {
  final Dio _dio;

  FoundersService(this._dio);

  Future<FoundersStatus> checkStatus() async {
    try {
      final response = await _dio.get(
          '${ApiConfig.baseUrl}/api/${ApiConfig.apiVersion}/founders/status');
      return FoundersStatus.fromJson(response.data);
    } catch (e) {
      // In case of error/offline, assume closed to be safe
      return FoundersStatus(
        isOpen: false,
        slotsTotal: 100,
        slotsTaken: 100,
        slotsRemaining: 0,
      );
    }
  }

  Future<ClaimResult> claimFounderSlot(String deviceUuid,
      {String? name, String? email}) async {
    try {
      final response = await _dio.post(
          '${ApiConfig.baseUrl}/api/${ApiConfig.apiVersion}/founders/claim',
          data: {
            'device_uuid': deviceUuid,
            'name': name,
            'email': email,
          });
      return ClaimResult.fromJson(response.data);
    } catch (e) {
      return ClaimResult(success: false, reason: 'NETWORK_ERROR');
    }
  }
}

class FoundersStatus {
  final bool isOpen;
  final int slotsTotal;
  final int slotsTaken;
  final int slotsRemaining;

  FoundersStatus({
    required this.isOpen,
    required this.slotsTotal,
    required this.slotsTaken,
    required this.slotsRemaining,
  });

  factory FoundersStatus.fromJson(Map<String, dynamic> json) {
    return FoundersStatus(
      isOpen: json['is_open'] ?? false,
      slotsTotal: json['slots_total'] ?? 100,
      slotsTaken: json['slots_taken'] ?? 0,
      slotsRemaining: json['slots_remaining'] ?? 0,
    );
  }
}

class ClaimResult {
  final bool success;
  final int? slot;
  final String? message;
  final String? reason;
  final bool alreadyFounder;

  ClaimResult({
    required this.success,
    this.slot,
    this.message,
    this.reason,
    this.alreadyFounder = false,
  });

  factory ClaimResult.fromJson(Map<String, dynamic> json) {
    return ClaimResult(
      success: json['success'] ?? false,
      slot: json['slot'],
      message: json['message'],
      reason: json['reason'],
      alreadyFounder: json['already_founder'] ?? false,
    );
  }
}
