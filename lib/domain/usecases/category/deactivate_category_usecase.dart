import 'package:dartz/dartz.dart';
import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para desactivar una categoría
class DeactivateCategoryUseCase {
  /// Repositorio de categorías
  final CategoryRepository repository;

  /// Constructor
  DeactivateCategoryUseCase(this.repository);

  /// Desactiva una categoría (soft delete)
  Future<Either<Failure, CategoryEntity>> call({
    required int categoryId,
  }) async {
    final result = await repository.getCategory(categoryId);

    return await result.fold(
      (failure) => Left(failure),
      (category) async {
        if (!category.isActive) {
          return const Left(ValidationFailure('Category is already inactive'));
        }

        final updatedCategory = category.copyWith(
          isActive: false,
          updatedAt: DateTime.now(),
        );

        return await repository.updateCategory(updatedCategory);
      },
    );
  }
}
