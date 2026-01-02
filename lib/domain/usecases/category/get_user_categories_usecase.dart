import 'package:dartz/dartz.dart';
import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para obtener categorías del usuario
class GetUserCategoriesUseCase {
  /// Repositorio de categorías
  final CategoryRepository repository;

  /// Constructor
  GetUserCategoriesUseCase(this.repository);

  /// Obtiene las categorías del usuario
  ///
  /// Filtros opcionales:
  /// - type: 'income' o 'expense'
  /// - activeOnly: solo activas
  Future<Either<Failure, List<CategoryEntity>>> call({
    required int userId,
    String? type,
    bool activeOnly = false,
  }) async {
    final result = await repository.getCategoriesByUser(userId);

    return result.fold(
      (failure) => Left(failure),
      (categories) {
        var filtered = categories;

        if (type != null) {
          filtered = filtered.where((c) => c.type == type).toList();
        }

        if (activeOnly) {
          filtered = filtered.where((c) => c.isActive).toList();
        }

        return Right(filtered);
      },
    );
  }
}
