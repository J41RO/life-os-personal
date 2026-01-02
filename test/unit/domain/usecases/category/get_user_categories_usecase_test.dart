import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/domain/repositories/category_repository.dart';
import 'package:personal_finance/domain/usecases/category/get_user_categories_usecase.dart';

import 'get_user_categories_usecase_test.mocks.dart';

@GenerateMocks([CategoryRepository])
void main() {
  late GetUserCategoriesUseCase useCase;
  late MockCategoryRepository mockRepository;

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = GetUserCategoriesUseCase(mockRepository);
  });

  group('GetUserCategoriesUseCase', () {
    const userId = 1;
    final testCategories = [
      CategoryEntity(
        id: 1,
        userId: userId,
        name: 'Food',
        type: 'expense',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryEntity(
        id: 2,
        userId: userId,
        name: 'Salary',
        type: 'income',
        isActive: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    test('should get and filter categories', () async {
      // Arrange
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => Right(testCategories));

      // Act
      final result = await useCase(
        userId: userId,
        type: 'expense',
        activeOnly: true,
      );

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return categories'),
        (categories) {
          expect(categories.length, 1);
        },
      );
    });

    test('should return all categories when no filters', () async {
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => Right(testCategories));

      final result = await useCase(userId: userId);

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return categories'),
        (categories) => expect(categories.length, 2),
      );
    });

    test('should filter by active status', () async {
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => Right(testCategories));

      final result = await useCase(userId: userId, activeOnly: true);

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return categories'),
        (categories) {
          expect(categories.length, 1);
          expect(categories.first.isActive, true);
        },
      );
    });
  });
}
