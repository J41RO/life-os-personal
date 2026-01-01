import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/transaction_entity.dart';

/// Repository interface para operaciones de Transacción
abstract class TransactionRepository {
  /// Obtiene una transacción por su ID
  Future<Either<Failure, TransactionEntity>> getTransaction(int id);

  /// Crea una nueva transacción
  Future<Either<Failure, TransactionEntity>> createTransaction(
    TransactionEntity transaction,
  );

  /// Actualiza una transacción existente
  Future<Either<Failure, TransactionEntity>> updateTransaction(
    TransactionEntity transaction,
  );

  /// Elimina una transacción por su ID
  Future<Either<Failure, void>> deleteTransaction(int id);

  /// Obtiene todas las transacciones de un usuario
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByUser(
    int userId,
  );

  /// Obtiene transacciones de una cuenta específica
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByAccount(
    int accountId,
  );

  /// Obtiene transacciones de una categoría específica
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByCategory(
    int categoryId,
  );

  /// Obtiene transacciones de un usuario filtradas por tipo
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByType(
    int userId,
    String type,
  );

  /// Obtiene transacciones en un rango de fechas
  Future<Either<Failure, List<TransactionEntity>>> getTransactionsByDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtiene transacciones recurrentes de un usuario
  Future<Either<Failure, List<TransactionEntity>>> getRecurringTransactions(
    int userId,
  );
}
