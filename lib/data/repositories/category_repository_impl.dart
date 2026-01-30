import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../datasources/local/i_user_local_data_source.dart';

class CategoryRepositoryImpl implements ICategoryRepository {
  final IUserLocalDataSource localDataSource;

  CategoryRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Category>>> getCategories(
    CategoryType type,
  ) async {
    try {
      final user = await localDataSource.getUser();
      final categories = await localDataSource.getCategories(user.id, type);
      return Right(categories);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveCategory(Category category) async {
    try {
      await localDataSource.saveCategory(category);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String id) async {
    try {
      await localDataSource.deleteCategory(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }
}
