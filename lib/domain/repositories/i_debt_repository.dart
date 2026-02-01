import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';

/// Repositorio encargado de la gestión de deudas (pasivos) del usuario.
/// Permite centralizar la persistencia y recuperación de compromisos financieros.
abstract class IDebtRepository {
  /// Obtiene la lista de todas las deudas (pasivos) del usuario.
  Future<Either<Failure, List<Liability>>> getDebts(String userId);

  /// Guarda o actualiza una deuda.
  Future<Either<Failure, void>> saveDebt(Liability debt, String userId);

  /// Elimina una deuda por su ID.
  Future<Either<Failure, void>> deleteDebt(String id);

  /// Actualiza el saldo restante de una cuenta de deuda.
  /// Esto se gatilla usualmente cuando se registra un pago (Gasto) vinculado a este pasivo.
  Future<Either<Failure, void>> updateDebtBalance(
    String id,
    double newRemainingAmount,
  );
}
