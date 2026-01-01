import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/data/models/account_model.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';

void main() {
  group('AccountModel', () {
    final testMap = {
      'id': 1,
      'user_id': 1,
      'name': 'Banco Davivienda',
      'type': 'bank',
      'balance': 1000.0,
      'initial_balance': 500.0,
      'currency': 'COP',
      'icon': 'bank',
      'color': '#FF5733',
      'is_active': 1,
      'created_at': '2025-01-01T00:00:00.000',
      'updated_at': '2025-01-01T00:00:00.000',
    };

    test('should create model from map', () {
      final model = AccountModel.fromMap(testMap);

      expect(model.id, 1);
      expect(model.userId, 1);
      expect(model.name, 'Banco Davivienda');
      expect(model.type, 'bank');
      expect(model.balance, 1000.0);
      expect(model.initialBalance, 500.0);
      expect(model.currency, 'COP');
      expect(model.icon, 'bank');
      expect(model.color, '#FF5733');
      expect(model.isActive, 1);
    });

    test('should convert model to map', () {
      const model = AccountModel(
        id: 1,
        userId: 1,
        name: 'Test Account',
        type: 'cash',
        balance: 500.0,
        initialBalance: 500.0,
        currency: 'USD',
        icon: 'cash',
        color: '#00FF00',
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map['id'], 1);
      expect(map['user_id'], 1);
      expect(map['name'], 'Test Account');
      expect(map['type'], 'cash');
      expect(map['balance'], 500.0);
      expect(map['initial_balance'], 500.0);
      expect(map['currency'], 'USD');
    });

    test('should convert model to map without optional fields', () {
      const model = AccountModel(
        userId: 1,
        name: 'Test',
        type: 'bank',
        balance: 100.0,
        initialBalance: 100.0,
        currency: 'USD',
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map.containsKey('id'), false);
      expect(map.containsKey('icon'), false);
      expect(map.containsKey('color'), false);
    });

    test('should convert entity to model', () {
      final entity = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Test Account',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000.0,
        currency: 'USD',
        icon: 'bank',
        color: '#FF0000',
        isActive: true,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = AccountModel.fromEntity(entity);

      expect(model.id, 1);
      expect(model.userId, 1);
      expect(model.name, 'Test Account');
      expect(model.type, 'bank');
      expect(model.balance, 1000.0);
      expect(model.isActive, 1);
    });

    test('should convert model to entity', () {
      const model = AccountModel(
        id: 1,
        userId: 1,
        name: 'Test Account',
        type: 'cash',
        balance: 500.0,
        initialBalance: 500.0,
        currency: 'USD',
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final entity = model.toEntity();

      expect(entity.id, 1);
      expect(entity.userId, 1);
      expect(entity.name, 'Test Account');
      expect(entity.type, 'cash');
      expect(entity.balance, 500.0);
      expect(entity.isActive, true);
    });

    test('should handle isActive conversion correctly', () {
      const activeModel = AccountModel(
        userId: 1,
        name: 'Active',
        type: 'bank',
        balance: 100.0,
        initialBalance: 100.0,
        currency: 'USD',
        isActive: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final inactiveModel = activeModel.toEntity().copyWith(isActive: false);
      final convertedModel = AccountModel.fromEntity(inactiveModel);

      expect(activeModel.toEntity().isActive, true);
      expect(convertedModel.isActive, 0);
    });

    test('should maintain data through conversions', () {
      final originalEntity = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Test Account',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000.0,
        currency: 'COP',
        icon: 'bank',
        color: '#FF5733',
        isActive: true,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = AccountModel.fromEntity(originalEntity);
      final convertedEntity = model.toEntity();

      expect(convertedEntity.id, originalEntity.id);
      expect(convertedEntity.name, originalEntity.name);
      expect(convertedEntity.balance, originalEntity.balance);
      expect(convertedEntity.isActive, originalEntity.isActive);
    });

    test('should implement Equatable correctly', () {
      final model1 = AccountModel.fromMap(testMap);
      final model2 = AccountModel.fromMap(testMap);

      expect(model1, model2);
      expect(model1.hashCode, model2.hashCode);
    });
  });
}
