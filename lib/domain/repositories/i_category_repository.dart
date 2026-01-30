import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';

abstract class ICategoryRepository {
  Future<Either<Failure, List<Category>>> getCategories(CategoryType type);
  Future<Either<Failure, void>> saveCategory(Category category);
  Future<Either<Failure, void>> deleteCategory(String id);
}
