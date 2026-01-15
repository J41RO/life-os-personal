import 'package:equatable/equatable.dart';

/// Clase base abstracta para failures
///
/// Los Failures representan errores a nivel de dominio/aplicación,
/// mientras que las Exceptions son errores técnicos.
/// Se usa Either<Failure, Success> en repositories y use cases.
abstract class Failure extends Equatable {
  /// Mensaje descriptivo del error
  final String message;

  /// Constructor base
  const Failure(this.message);

  @override
  List<Object> get props => [message];

  @override
  String toString() => '$runtimeType: $message';
}

/// Failure para errores de base de datos
class DatabaseFailure extends Failure {
  /// Constructor
  const DatabaseFailure(super.message);
}

/// Failure para errores de cache/storage
class CacheFailure extends Failure {
  /// Constructor
  const CacheFailure(super.message);
}

/// Failure para errores de validación
class ValidationFailure extends Failure {
  /// Constructor
  const ValidationFailure(super.message);
}

/// Failure para errores de red (futuro)
class NetworkFailure extends Failure {
  /// Constructor
  const NetworkFailure(super.message);
}

/// Failure genérico para errores inesperados
class UnexpectedFailure extends Failure {
  /// Constructor
  const UnexpectedFailure(super.message);
}

/// Failure para errores del servidor
class ServerFailure extends Failure {
  /// Constructor
  const ServerFailure(super.message);
}
