import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/user_model.dart';

/// Implementación del repositorio de usuarios usando SQLite
class UserRepositoryImpl implements UserRepository {
  /// Instancia de DatabaseHelper para acceso a datos
  final DatabaseHelper databaseHelper;

  /// Constructor principal que recibe [DatabaseHelper]
  UserRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, UserEntity>> getUser(int id) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (results.isEmpty) {
        return const Left(DatabaseFailure('User not found'));
      }

      final model = UserModel.fromMap(results.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString())); // sqflite exception
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get user: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> createUser(UserEntity user) async {
    try {
      final db = await databaseHelper.database;
      final model = UserModel.fromEntity(user);
      final map = model.toMap();

      final id = await db.insert('users', map);

      // Obtener el usuario recién creado con su ID
      final createdUser = user.copyWith(id: id);
      return Right(createdUser);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to create user: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateUser(UserEntity user) async {
    try {
      if (user.id == null) {
        return const Left(ValidationFailure('User ID is required for update'));
      }

      final db = await databaseHelper.database;
      final model = UserModel.fromEntity(user);
      final map = model.toMap();

      final rowsAffected = await db.update(
        'users',
        map,
        where: 'id = ?',
        whereArgs: [user.id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('User not found'));
      }

      return Right(user);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to update user: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser(int id) async {
    try {
      final db = await databaseHelper.database;
      final rowsAffected = await db.delete(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('User not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to delete user: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'users',
        limit: 1,
        orderBy: 'created_at ASC',
      );

      if (results.isEmpty) {
        return const Right(null);
      }

      final model = UserModel.fromMap(results.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
          UnexpectedFailure('Failed to get current user: ${e.toString()}'));
    }
  }
}
