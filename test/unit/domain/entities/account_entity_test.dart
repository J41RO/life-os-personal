import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';

void main() {
  group('AccountEntity', () {
    final testDate = DateTime(2025, 1, 1);

    test('should create entity with all properties', () {
      final entity = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Banco Davivienda',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 500.0,
        currency: 'COP',
        icon: 'bank',
        color: '#FF5733',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.id, 1);
      expect(entity.userId, 1);
      expect(entity.name, 'Banco Davivienda');
      expect(entity.type, 'bank');
      expect(entity.balance, 1000.0);
      expect(entity.initialBalance, 500.0);
      expect(entity.currency, 'COP');
      expect(entity.icon, 'bank');
      expect(entity.color, '#FF5733');
      expect(entity.isActive, true);
    });

    test('should calculate balance difference correctly', () {
      final entity = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Test Account',
        type: 'cash',
        balance: 1000.0,
        initialBalance: 500.0,
        currency: 'USD',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.balanceDifference, 500.0);
    });

    test('should check if has positive balance', () {
      final positiveEntity = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Positive Account',
        type: 'bank',
        balance: 100.0,
        initialBalance: 0.0,
        currency: 'USD',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final negativeEntity = AccountEntity(
        id: 2,
        userId: 1,
        name: 'Negative Account',
        type: 'bank',
        balance: -50.0,
        initialBalance: 0.0,
        currency: 'USD',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(positiveEntity.hasPositiveBalance, true);
      expect(negativeEntity.hasPositiveBalance, false);
    });

    test('should support copyWith', () {
      final entity = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Original',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000.0,
        currency: 'USD',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final copied = entity.copyWith(
        name: 'Updated',
        balance: 1500.0,
        isActive: false,
      );

      expect(copied.id, entity.id);
      expect(copied.name, 'Updated');
      expect(copied.balance, 1500.0);
      expect(copied.isActive, false);
      expect(copied.type, entity.type);
    });

    test('should implement Equatable correctly', () {
      final entity1 = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000.0,
        currency: 'USD',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final entity2 = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Test',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000.0,
        currency: 'USD',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity1, entity2);
      expect(entity1.hashCode, entity2.hashCode);
    });

    test('should have toString', () {
      final entity = AccountEntity(
        id: 1,
        userId: 1,
        name: 'Test Account',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000.0,
        currency: 'USD',
        isActive: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.toString(), contains('AccountEntity'));
      expect(entity.toString(), contains('Test Account'));
      expect(entity.toString(), contains('1000.0'));
    });
  });
}
