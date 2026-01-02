import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/domain/repositories/category_repository.dart';
import 'package:personal_finance/domain/usecases/category/get_category_hierarchy_usecase.dart';

import 'get_category_hierarchy_usecase_test.mocks.dart';

@GenerateMocks([CategoryRepository])
void main() {
  late GetCategoryHierarchyUseCase useCase;
  late MockCategoryRepository mockRepository;

  setUp(() {
    mockRepository = MockCategoryRepository();
    useCase = GetCategoryHierarchyUseCase(mockRepository);
  });

  group('GetCategoryHierarchyUseCase', () {
    const userId = 1;
    final parent = CategoryEntity(
      id: 1,
      userId: userId,
      name: 'Parent',
      type: 'expense',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final child = CategoryEntity(
      id: 2,
      userId: userId,
      name: 'Child',
      type: 'expense',
      parentId: 1,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should return hierarchy correctly', () async {
      // Arrange
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => Right([parent, child]));

      // Act
      final result = await useCase(userId: userId);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return hierarchy'),
        (hierarchy) {
          expect(hierarchy.length, 1);
          expect(hierarchy.first.category, parent);
          expect(hierarchy.first.children.length, 1);

          expect(hierarchy.first.children.first, child);
        },
      );
    });

    test('should filter hierarchy by type', () async {
      when(mockRepository.getCategoriesByUser(userId))
          .thenAnswer((_) async => Right([parent, child]));

      final result = await useCase(userId: userId, type: 'expense');

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return hierarchy'),
        (hierarchy) {
          expect(hierarchy.length, 1);
        },
      );
    });
  });
}
