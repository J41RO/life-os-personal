import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/category_model.dart';
// Note: We don't import exceptions.dart to avoid unused import warning if we only use DatabaseException from sqflite or if we catch generic objects.
// Actually, we use UnexpectedFailure and ValidationFailure, so we need failures.dart.
// If we catch DatabaseException from sqflite, we don't need our own wrapper unless we throw it.
// In previous repos we had: import '../../core/errors/exceptions.dart' hide DatabaseException;
// But later removed it because it was unused. Let's stick to what works: only import what is used.

/// Implementación del repositorio de categorías usando SQLite
class CategoryRepositoryImpl implements CategoryRepository {
  /// Instancia de DatabaseHelper para acceso a datos
  final DatabaseHelper databaseHelper;

  /// Constructor principal
  CategoryRepositoryImpl({required this.databaseHelper});

  @override
  Future<Either<Failure, CategoryEntity>> getCategory(int id) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'categories',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (results.isEmpty) {
        return const Left(DatabaseFailure('Category not found'));
      }

      final model = CategoryModel.fromMap(results.first);
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to get category: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> createCategory(
    CategoryEntity category,
  ) async {
    try {
      final db = await databaseHelper.database;
      final model = CategoryModel.fromEntity(category);
      final map = model.toMap();

      final id = await db.insert('categories', map);

      final createdCategory = category.copyWith(id: id);
      return Right(createdCategory);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to create category: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> updateCategory(
    CategoryEntity category,
  ) async {
    try {
      if (category.id == null) {
        return const Left(
            ValidationFailure('Category ID is required for update'));
      }

      final db = await databaseHelper.database;
      final model = CategoryModel.fromEntity(category);
      final map = model.toMap();

      final rowsAffected = await db.update(
        'categories',
        map,
        where: 'id = ?',
        whereArgs: [category.id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Category not found'));
      }

      return Right(category);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to update category: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(int id) async {
    try {
      final db = await databaseHelper.database;
      final rowsAffected = await db.delete(
        'categories',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (rowsAffected == 0) {
        return const Left(DatabaseFailure('Category not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to delete category: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategoriesByUser(
    int userId,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'categories',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'display_order ASC, name ASC',
      );

      final categories =
          results.map((map) => CategoryModel.fromMap(map).toEntity()).toList();

      return Right(categories);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to get categories: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategoriesByType(
    int userId,
    String type,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'categories',
        where: 'user_id = ? AND type = ?',
        whereArgs: [userId, type],
        orderBy: 'display_order ASC, name ASC',
      );

      final categories =
          results.map((map) => CategoryModel.fromMap(map).toEntity()).toList();

      return Right(categories);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to get categories by type: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getRootCategories(
    int userId,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'categories',
        where: 'user_id = ? AND parent_id IS NULL',
        whereArgs: [userId],
        orderBy: 'display_order ASC, name ASC',
      );

      final categories =
          results.map((map) => CategoryModel.fromMap(map).toEntity()).toList();

      return Right(categories);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to get root categories: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getSubcategories(
    int parentId,
  ) async {
    try {
      final db = await databaseHelper.database;
      final results = await db.query(
        'categories',
        where: 'parent_id = ?',
        whereArgs: [parentId],
        orderBy: 'display_order ASC, name ASC',
      );

      final categories =
          results.map((map) => CategoryModel.fromMap(map).toEntity()).toList();

      return Right(categories);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to get subcategories: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> reorderCategories(
      List<CategoryEntity> categories) async {
    try {
      final db = await databaseHelper.database;
      await db.transaction((txn) async {
        for (int i = 0; i < categories.length; i++) {
          final category = categories[i];
          if (category.id != null) {
            await txn.update(
              'categories',
              {'display_order': i},
              where: 'id = ?',
              whereArgs: [category.id],
            );
          }
        }
      });
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to reorder categories: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> mergeCategories(
      int sourceId, int destinationId) async {
    try {
      final db = await databaseHelper.database;
      await db.transaction((txn) async {
        // 1. Mover transacciones
        await txn.update(
          'transactions',
          {'category_id': destinationId},
          where: 'category_id = ?',
          whereArgs: [sourceId],
        );

        // 2. Mover subcategorías (re-parent)
        await txn.update(
          'categories',
          {'parent_id': destinationId},
          where: 'parent_id = ?',
          whereArgs: [sourceId],
        );

        // 3. Eliminar categoría origen
        // Usamos delete para asegurar integridad, aunque desactivar sería otra opción.
        // Asumimos 'hard delete' ya que se fusionó.
        await txn.delete(
          'categories',
          where: 'id = ?',
          whereArgs: [sourceId],
        );
      });
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.toString()));
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to merge categories: ${e.toString()}'),
      );
    }
  }
}
