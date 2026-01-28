import 'package:dio/dio.dart';
import '../config/api_config.dart';

enum FeedbackType { bug, suggestion, general }

class FeedbackService {
  final Dio _dio;

  FeedbackService(this._dio);

  Future<void> sendFeedback({
    required String deviceUuid,
    required FeedbackType type,
    required String message,
    String? screenshot,
  }) async {
    try {
      await _dio.post(ApiConfig.feedbackUrl, data: {
        'device_uuid': deviceUuid,
        'type': type.name,
        'message': message,
        if (screenshot != null) 'screenshot': screenshot,
      });
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(
            'Server Error: ${e.response?.statusCode} - ${e.response?.data}');
      }
      throw Exception('Network Error: $e');
    }
  }
}
