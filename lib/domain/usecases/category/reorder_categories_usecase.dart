import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';

class ReorderCategoriesUseCase {
  final CategoryRepository repository;

  ReorderCategoriesUseCase(this.repository);

  Future<Either<Failure, void>> call(List<CategoryEntity> categories) async {
    return await repository.reorderCategories(categories);
  }
}
