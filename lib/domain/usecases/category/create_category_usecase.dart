import 'package:dartz/dartz.dart';
import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para crear una nueva categoría
class CreateCategoryUseCase {
  /// Repositorio de categorías
  final CategoryRepository repository;

  /// Constructor
  CreateCategoryUseCase(this.repository);

  /// Crea una nueva categoría
  ///
  /// Validaciones:
  /// - Nombre no vacío y único por tipo
  /// - Tipo válido (income/expense)
  /// - Parent ID debe existir si se proporciona
  Future<Either<Failure, CategoryEntity>> call({
    required int userId,
    required String name,
    required String type,
    int? parentId,
    String? icon,
    String? color,
  }) async {
    // Validaciones básicas
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Category name cannot be empty'));
    }

    if (name.length < 2) {
      return const Left(
          ValidationFailure('Category name must be at least 2 characters'));
    }

    const validTypes = ['income', 'expense'];
    if (!validTypes.contains(type)) {
      return const Left(ValidationFailure('Type must be income or expense'));
    }

    // Verificar nombre único
    final categoriesResult = await repository.getCategoriesByUser(userId);

    return await categoriesResult.fold(
      (failure) => Left(failure),
      (categories) async {
        final nameExists = categories.any(
          (cat) =>
              cat.name.toLowerCase() == name.trim().toLowerCase() &&
              cat.type == type &&
              cat.isActive, // Sólo validar contra categorías activas
        );

        if (nameExists) {
          return const Left(
              ValidationFailure('Category name already exists for this type'));
        }

        // Validar parent si existe
        if (parentId != null) {
          final parentExists = categories.any((cat) => cat.id == parentId);
          if (!parentExists) {
            return const Left(
                ValidationFailure('Parent category does not exist'));
          }
        }

        final now = DateTime.now();
        final category = CategoryEntity(
          userId: userId,
          name: name.trim(),
          type: type,
          parentId: parentId,
          icon: icon,
          color: color,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        );

        return await repository.createCategory(category);
      },
    );
  }
}
