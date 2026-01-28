class ApiConfig {
  static const String baseUrl = 'https://api.mestocker.com';
  static const String apiVersion = 'v1';

  static String get foundersStatusUrl =>
      '$baseUrl/api/$apiVersion/founders/status';
  static String get telemetryUrl => '$baseUrl/api/$apiVersion/telemetry';
  static String get feedbackUrl => '$baseUrl/api/$apiVersion/feedback';
}
