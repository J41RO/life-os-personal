import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';

void main() {
  group('CategoryEntity', () {
    final testDate = DateTime(2025, 1, 1);

    test('should create entity with all properties', () {
      final entity = CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Alimentación',
        type: 'expense',
        icon: 'restaurant',
        color: '#FF5722',
        parentId: null,
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.id, 1);
      expect(entity.userId, 1);
      expect(entity.name, 'Alimentación');
      expect(entity.type, 'expense');
      expect(entity.icon, 'restaurant');
      expect(entity.color, '#FF5722');
      expect(entity.parentId, null);
      expect(entity.isActive, true);
    });

    test('should identify root category', () {
      final rootCategory = CategoryEntity(
        userId: 1,
        name: 'Alimentación',
        type: 'expense',
        parentId: null,
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(rootCategory.isRoot, true);
      expect(rootCategory.isSubcategory, false);
    });

    test('should identify subcategory', () {
      final subcategory = CategoryEntity(
        userId: 1,
        name: 'Restaurantes',
        type: 'expense',
        parentId: 1,
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(subcategory.isRoot, false);
      expect(subcategory.isSubcategory, true);
    });

    test('should identify income category', () {
      final incomeCategory = CategoryEntity(
        userId: 1,
        name: 'Salario',
        type: 'income',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(incomeCategory.isIncome, true);
      expect(incomeCategory.isExpense, false);
    });

    test('should identify expense category', () {
      final expenseCategory = CategoryEntity(
        userId: 1,
        name: 'Transporte',
        type: 'expense',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(expenseCategory.isIncome, false);
      expect(expenseCategory.isExpense, true);
    });

    test('should support copyWith', () {
      final entity = CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Original',
        type: 'expense',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final copied = entity.copyWith(
        name: 'Updated',
        parentId: 5,
        isActive: false,
      );

      expect(copied.id, entity.id);
      expect(copied.name, 'Updated');
      expect(copied.parentId, 5);
      expect(copied.isActive, false);
      expect(copied.type, entity.type);
    });

    test('should implement Equatable correctly', () {
      final entity1 = CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'expense',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final entity2 = CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'expense',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity1, entity2);
      expect(entity1.hashCode, entity2.hashCode);
    });

    test('should have toString', () {
      final entity = CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Test Category',
        type: 'expense',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.toString(), contains('CategoryEntity'));
      expect(entity.toString(), contains('Test Category'));
      expect(entity.toString(), contains('expense'));
    });
  });
}
