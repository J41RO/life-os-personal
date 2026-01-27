import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/domain/repositories/category_repository.dart';
import 'package:personal_finance/domain/usecases/category/merge_categories_usecase.dart';

import 'merge_categories_usecase_test.mocks.dart';

@GenerateMocks([CategoryRepository])
void main() {
  late MergeCategoriesUseCase usecase;
  late MockCategoryRepository mockCategoryRepository;

  setUp(() {
    mockCategoryRepository = MockCategoryRepository();
    usecase = MergeCategoriesUseCase(mockCategoryRepository);
  });

  const tSourceId = 1;
  const tDestId = 2;

  test(
    'should call mergeCategories on the repository',
    () async {
      // arrange
      when(mockCategoryRepository.mergeCategories(any, any))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await usecase(tSourceId, tDestId);

      // assert
      expect(result, const Right(null));
      verify(mockCategoryRepository.mergeCategories(tSourceId, tDestId));
      verifyNoMoreInteractions(mockCategoryRepository);
    },
  );
}
