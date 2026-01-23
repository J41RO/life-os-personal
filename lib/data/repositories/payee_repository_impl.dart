import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/payee_entity.dart';
import '../../domain/repositories/payee_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/payee_model.dart';
// import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // Unused

class PayeeRepositoryImpl implements PayeeRepository {
  final DatabaseHelper databaseHelper;

  PayeeRepositoryImpl(this.databaseHelper);

  @override
  Future<Either<Failure, List<PayeeEntity>>> getPayeesByUser(int userId) async {
    try {
      final db = await databaseHelper.database;
      final result = await db.query(
        'payees',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      final payees = result.map((json) => PayeeModel.fromJson(json)).toList();
      return Right(payees);
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetching payees: $e'));
    }
  }

  @override
  Future<Either<Failure, PayeeEntity>> createPayee(PayeeEntity payee) async {
    try {
      final db = await databaseHelper.database;
      final payeeModel = PayeeModel(
        id: payee.id,
        userId: payee.userId,
        name: payee.name,
        type: payee.type,
        createdAt: payee.createdAt,
        updatedAt: payee.updatedAt,
      );

      final id = await db.insert('payees', payeeModel.toJson());
      return Right(payeeModel.copyWith(id: id));
    } catch (e) {
      return Left(DatabaseFailure('Failed to create payee: $e'));
    }
  }

  @override
  Future<Either<Failure, PayeeEntity>> updatePayee(PayeeEntity payee) async {
    try {
      final db = await databaseHelper.database;
      final payeeModel = PayeeModel(
        id: payee.id,
        userId: payee.userId,
        name: payee.name,
        type: payee.type,
        createdAt: payee.createdAt,
        updatedAt: DateTime.now(),
      );

      await db.update(
        'payees',
        payeeModel.toJson(),
        where: 'id = ?',
        whereArgs: [payee.id],
      );
      return Right(payeeModel);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update payee: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deletePayee(int payeeId) async {
    try {
      final db = await databaseHelper.database;
      await db.delete(
        'payees',
        where: 'id = ?',
        whereArgs: [payeeId],
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete payee: $e'));
    }
  }
}
