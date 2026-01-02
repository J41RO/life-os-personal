import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/domain/repositories/category_repository.dart';
import 'package:personal_finance/domain/usecases/category/deactivate_category_usecase.dart';

import 'deactivate_category_usecase_test.mocks.dart';

@GenerateMocks([CategoryRepository])
void main() {
  late DeactivateCategoryUseCase useCase;
  late MockCategoryRepository mockRepository;

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = DeactivateCategoryUseCase(mockRepository);
  });

  group('DeactivateCategoryUseCase', () {
    final category = CategoryEntity(
      id: 1,
      userId: 1,
      name: 'Food',
      type: 'expense',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should deactivate available category', () async {
      // Arrange
      when(mockRepository.getCategory(1))
          .thenAnswer((_) async => Right(category));
      when(mockRepository.updateCategory(any))
          .thenAnswer((_) async => Right(category.copyWith(isActive: false)));

      // Act
      final result = await useCase(categoryId: 1);

      // Assert
      expect(result.isRight(), true);
      verify(mockRepository.updateCategory(
        argThat(predicate<CategoryEntity>((c) => c.isActive == false)),
      ));
    });

    test('should fail if already inactive', () async {
      // Arrange
      when(mockRepository.getCategory(1))
          .thenAnswer((_) async => Right(category.copyWith(isActive: false)));

      // Act
      final result = await useCase(categoryId: 1);

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should fail when category not found', () async {
      when(mockRepository.getCategory(999))
          .thenAnswer((_) async => const Left(DatabaseFailure('Not found')));

      final result = await useCase(categoryId: 999);

      expect(result.isLeft(), true);
    });
  });
}
