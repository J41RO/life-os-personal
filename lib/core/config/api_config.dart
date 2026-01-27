class ApiConfig {
  static const String baseUrl =
      'http://localhost:3001'; // TODO: Change back to https://api.mestocker.com for prod
  static const String apiVersion = 'v1';

  static String get foundersStatusUrl =>
      '$baseUrl/api/$apiVersion/founders/status';
  static String get telemetryUrl => '$baseUrl/api/$apiVersion/telemetry';
  static String get feedbackUrl => '$baseUrl/api/$apiVersion/feedback';
}
