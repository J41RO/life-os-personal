import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/debt_entity.dart';

abstract class DebtRepository {
  /// Get all debts for a user, correctly ordered by due date/status
  Future<Either<Failure, List<DebtEntity>>> getDebts(int userId);

  /// Get a single debt by ID
  Future<Either<Failure, DebtEntity>> getDebt(int id);

  /// Create a new debt
  Future<Either<Failure, DebtEntity>> createDebt(DebtEntity debt);

  /// Update an existing debt (e.g., payment made, details changed)
  Future<Either<Failure, DebtEntity>> updateDebt(DebtEntity debt);

  /// Delete a debt
  Future<Either<Failure, void>> deleteDebt(int id);
}
