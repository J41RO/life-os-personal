import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/domain/repositories/category_repository.dart';
import 'package:personal_finance/domain/usecases/category/create_category_usecase.dart';

import 'create_category_usecase_test.mocks.dart';

@GenerateMocks([CategoryRepository])
void main() {
  late CreateCategoryUseCase useCase;
  late MockCategoryRepository mockRepository;

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = CreateCategoryUseCase(mockRepository);
  });

  group('CreateCategoryUseCase', () {
    const userId = 1;
    const categoryName = 'Food';
    const type = 'expense';

    test('should create category successfully', () async {
      // Arrange
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => const Right([]));
      when(mockRepository.createCategory(any))
          .thenAnswer((_) async => Right(CategoryEntity(
                id: 1,
                userId: userId,
                name: categoryName,
                type: type,
                isActive: true,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));

      // Act
      final result = await useCase(
        userId: userId,
        name: categoryName,
        type: type,
      );

      // Assert
      expect(result.isRight(), true);
      verify(mockRepository.createCategory(any));
    });

    test('should fail when name exists', () async {
      // Arrange
      final existing = CategoryEntity(
        id: 1,
        userId: userId,
        name: categoryName,
        type: type,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => Right([existing]));

      // Act
      final result = await useCase(
        userId: userId,
        name: categoryName,
        type: type,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should fail when parent does not exist', () async {
      // Arrange
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => const Right([]));

      // Act
      final result = await useCase(
        userId: userId,
        name: categoryName,
        type: type,
        parentId: 999,
      );

      // Assert

      expect(result.isLeft(), true);
      verifyNever(mockRepository.createCategory(any));
    });

    test('should fail when name is empty', () async {
      final result = await useCase(
        userId: userId,
        name: '',
        type: type,
      );
      expect(result.isLeft(), true);
    });

    test('should fail when name is too short', () async {
      final result = await useCase(
        userId: userId,
        name: 'A',
        type: type,
      );
      expect(result.isLeft(), true);
    });

    test('should fail when type is invalid', () async {
      final result = await useCase(
        userId: userId,
        name: categoryName,
        type: 'invalid',
      );
      expect(result.isLeft(), true);
    });
  });
}
