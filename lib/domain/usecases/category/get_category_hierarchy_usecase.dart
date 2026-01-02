import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';
import '../../../core/errors/failures.dart';

/// Clase auxiliar para representar jerarquía
class CategoryWithChildren extends Equatable {
  /// Categoría padre
  final CategoryEntity category;

  /// Lista de subcategorías
  final List<CategoryEntity> children;

  /// Constructor
  const CategoryWithChildren({
    required this.category,
    required this.children,
  });

  @override
  List<Object?> get props => [category, children];
}

/// UseCase para obtener la jerarquía de categorías
class GetCategoryHierarchyUseCase {
  /// Repositorio de categorías
  final CategoryRepository repository;

  /// Constructor
  GetCategoryHierarchyUseCase(this.repository);

  /// Obtiene las categorías organizadas jerárquicamente
  Future<Either<Failure, List<CategoryWithChildren>>> call({
    required int userId,
    String? type,
  }) async {
    final result = await repository.getCategoriesByUser(userId);

    return result.fold(
      (failure) => Left(failure),
      (allCategories) {
        // Filtrar por tipo si es necesario
        var filtered = allCategories;
        if (type != null) {
          filtered = filtered.where((c) => c.type == type).toList();
        }

        // Separar padres e hijos
        final parents = filtered.where((c) => c.parentId == null).toList();
        final children = filtered.where((c) => c.parentId != null).toList();

        // Construir jerarquía
        final hierarchy = parents.map((parent) {
          final myChildren =
              children.where((child) => child.parentId == parent.id).toList();
          return CategoryWithChildren(category: parent, children: myChildren);
        }).toList();

        return Right(hierarchy);
      },
    );
  }
}
