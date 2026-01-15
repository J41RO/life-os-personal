/// Exception base para errores de base de datos
class DatabaseException implements Exception {
  /// Mensaje de error
  final String message;

  /// Constructor
  DatabaseException(this.message);

  @override
  String toString() => 'DatabaseException: $message';
}

/// Exception para errores de cache/storage local
class CacheException implements Exception {
  /// Mensaje de error
  final String message;

  /// Constructor
  CacheException(this.message);

  @override
  String toString() => 'CacheException: $message';
}

/// Exception para errores de validación de datos
class ValidationException implements Exception {
  /// Mensaje de error
  final String message;

  /// Constructor
  ValidationException(this.message);

  @override
  String toString() => 'ValidationException: $message';
}

/// Exception para errores de red (futuro uso si se agrega sync)
class NetworkException implements Exception {
  /// Mensaje de error
  final String message;

  /// Constructor
  NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}

/// Exception para errores del servidor (5xx, 4xx)
class ServerException implements Exception {
  /// Mensaje de error
  final String message;

  /// Constructor
  ServerException({required this.message});

  @override
  String toString() => 'ServerException: $message';
}
