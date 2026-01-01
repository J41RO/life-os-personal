import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/data/models/category_model.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';

void main() {
  group('CategoryModel', () {
    final testMap = {
      'id': 1,
      'user_id': 1,
      'name': 'Alimentación',
      'type': 'expense',
      'icon': 'restaurant',
      'color': '#FF5722',
      'parent_id': null,
      'is_active': 1,
      'created_at': '2025-01-01T00:00:00.000',
      'updated_at': '2025-01-01T00:00:00.000',
    };

    test('should create model from map', () {
      final model = CategoryModel.fromMap(testMap);

      expect(model.id, 1);
      expect(model.userId, 1);
      expect(model.name, 'Alimentación');
      expect(model.type, 'expense');
      expect(model.icon, 'restaurant');
      expect(model.color, '#FF5722');
      expect(model.parentId, null);
      expect(model.isActive, 1);
    });

    test('should create model from map with parent_id', () {
      final mapWithParent = {...testMap, 'parent_id': 5};
      final model = CategoryModel.fromMap(mapWithParent);

      expect(model.parentId, 5);
    });

    test('should convert model to map', () {
      const model = CategoryModel(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'income',
        icon: 'money',
        color: '#00FF00',
        parentId: 3,
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map['id'], 1);
      expect(map['user_id'], 1);
      expect(map['name'], 'Test');
      expect(map['type'], 'income');
      expect(map['parent_id'], 3);
    });

    test('should convert model to map without optional fields', () {
      const model = CategoryModel(
        userId: 1,
        name: 'Test',
        type: 'expense',
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map.containsKey('id'), false);
      expect(map.containsKey('icon'), false);
      expect(map.containsKey('color'), false);
      expect(map.containsKey('parent_id'), false);
    });

    test('should convert entity to model', () {
      final entity = CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'expense',
        icon: 'food',
        color: '#FF0000',
        parentId: 2,
        isActive: true,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = CategoryModel.fromEntity(entity);

      expect(model.id, 1);
      expect(model.userId, 1);
      expect(model.name, 'Test');
      expect(model.type, 'expense');
      expect(model.parentId, 2);
      expect(model.isActive, 1);
    });

    test('should convert model to entity', () {
      const model = CategoryModel(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'income',
        parentId: 5,
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final entity = model.toEntity();

      expect(entity.id, 1);
      expect(entity.userId, 1);
      expect(entity.name, 'Test');
      expect(entity.type, 'income');
      expect(entity.parentId, 5);
      expect(entity.isActive, true);
    });

    test('should handle isActive conversion correctly', () {
      const activeModel = CategoryModel(
        userId: 1,
        name: 'Active',
        type: 'expense',
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final inactiveModel = activeModel.toEntity().copyWith(isActive: false);
      final convertedModel = CategoryModel.fromEntity(inactiveModel);

      expect(activeModel.toEntity().isActive, true);
      expect(convertedModel.isActive, 0);
    });

    test('should maintain data through conversions', () {
      final originalEntity = CategoryEntity(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'expense',
        icon: 'food',
        color: '#FF5733',
        parentId: 3,
        isActive: true,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = CategoryModel.fromEntity(originalEntity);
      final convertedEntity = model.toEntity();

      expect(convertedEntity.id, originalEntity.id);
      expect(convertedEntity.name, originalEntity.name);
      expect(convertedEntity.type, originalEntity.type);
      expect(convertedEntity.parentId, originalEntity.parentId);
      expect(convertedEntity.isActive, originalEntity.isActive);
    });

    test('should implement Equatable correctly', () {
      final model1 = CategoryModel.fromMap(testMap);
      final model2 = CategoryModel.fromMap(testMap);

      expect(model1, model2);
      expect(model1.hashCode, model2.hashCode);
    });
  });
}
