import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/category_repository.dart';

class MergeCategoriesUseCase {
  final CategoryRepository repository;

  MergeCategoriesUseCase(this.repository);

  Future<Either<Failure, void>> call(int sourceId, int destinationId) async {
    return await repository.mergeCategories(sourceId, destinationId);
  }
}
