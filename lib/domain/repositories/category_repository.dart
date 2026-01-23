import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/category_entity.dart';

/// Repository interface para operaciones de Categoría
abstract class CategoryRepository {
  /// Obtiene una categoría por su ID
  Future<Either<Failure, CategoryEntity>> getCategory(int id);

  /// Crea una nueva categoría
  Future<Either<Failure, CategoryEntity>> createCategory(
      CategoryEntity category);

  /// Actualiza una categoría existente
  Future<Either<Failure, CategoryEntity>> updateCategory(
      CategoryEntity category);

  /// Elimina una categoría por su ID
  Future<Either<Failure, void>> deleteCategory(int id);

  /// Obtiene todas las categorías de un usuario
  Future<Either<Failure, List<CategoryEntity>>> getCategoriesByUser(int userId);

  /// Obtiene categorías de un usuario filtradas por tipo (income/expense)
  Future<Either<Failure, List<CategoryEntity>>> getCategoriesByType(
    int userId,
    String type,
  );

  /// Obtiene solo las categorías raíz (sin padre)
  Future<Either<Failure, List<CategoryEntity>>> getRootCategories(int userId);

  /// Obtiene las subcategorías de una categoría padre
  Future<Either<Failure, List<CategoryEntity>>> getSubcategories(int parentId);

  /// Reordena una lista de categorías
  Future<Either<Failure, void>> reorderCategories(
      List<CategoryEntity> categories);

  Future<Either<Failure, void>> mergeCategories(
      int sourceId, int destinationId);
}
