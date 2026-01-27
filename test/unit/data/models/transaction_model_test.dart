import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/data/models/transaction_model.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';

void main() {
  group('TransactionModel', () {
    final expenseMap = {
      'id': 1,
      'user_id': 1,
      'account_id': 5,
      'category_id': 10,
      'type': 'expense',
      'amount': 150.0,
      'description': 'Groceries',
      'transaction_date': '2024-12-31',
      'from_account_id': null,
      'to_account_id': null,
      'notes': 'Weekly shopping',
      'tags': 'food,shopping',
      'is_recurring': 0,
      'created_at': '2025-01-01T00:00:00.000',
      'updated_at': '2025-01-01T00:00:00.000',
    };

    test('should create expense model from map', () {
      final model = TransactionModel.fromMap(expenseMap);

      expect(model.id, 1);
      expect(model.userId, 1);
      expect(model.accountId, 5);
      expect(model.categoryId, 10);
      expect(model.type, 'expense');
      expect(model.amount, 150.0);
      expect(model.description, 'Groceries');
      expect(model.fromAccountId, null);
      expect(model.toAccountId, null);
    });

    test('should create transfer model from map', () {
      final transferMap = {
        ...expenseMap,
        'type': 'transfer',
        'category_id': null,
        'from_account_id': 5,
        'to_account_id': 7,
      };

      final model = TransactionModel.fromMap(transferMap);

      expect(model.type, 'transfer');
      expect(model.fromAccountId, 5);
      expect(model.toAccountId, 7);
      expect(model.categoryId, null);
    });

    test('should convert model to map', () {
      const model = TransactionModel(
        id: 1,
        userId: 1,
        accountId: 5,
        categoryId: 10,
        type: 'income',
        amount: 5000.0,
        description: 'Salary',
        transactionDate: '2024-12-31',
        isRecurring: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map['id'], 1);
      expect(map['user_id'], 1);
      expect(map['type'], 'income');
      expect(map['amount'], 5000.0);
      expect(map['is_recurring'], 1);
    });

    test('should convert model to map without optional fields', () {
      const model = TransactionModel(
        userId: 1,
        accountId: 5,
        type: 'expense',
        amount: 100.0,
        transactionDate: '2024-12-31',
        isRecurring: 0,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map.containsKey('id'), false);
      expect(map.containsKey('category_id'), false);
      expect(map.containsKey('description'), false);
      expect(map.containsKey('from_account_id'), false);
      expect(map.containsKey('to_account_id'), false);
    });

    test('should convert entity to model', () {
      final entity = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 5,
        categoryId: 10,
        type: 'expense',
        amount: 150.0,
        description: 'Test',
        transactionDate: DateTime(2024, 12, 31),
        tags: 'food,shopping',
        isRecurring: true,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = TransactionModel.fromEntity(entity);

      expect(model.id, 1);
      expect(model.type, 'expense');
      expect(model.amount, 150.0);
      expect(model.transactionDate, '2024-12-31');
      expect(model.isRecurring, 1);
    });

    test('should convert model to entity', () {
      final model = TransactionModel.fromMap(expenseMap);
      final entity = model.toEntity();

      expect(entity.id, 1);
      expect(entity.type, 'expense');
      expect(entity.amount, 150.0);
      expect(entity.transactionDate, DateTime(2024, 12, 31));
      expect(entity.isRecurring, false);
    });

    test('should handle isRecurring conversion', () {
      const recurringModel = TransactionModel(
        userId: 1,
        accountId: 5,
        type: 'income',
        amount: 1000.0,
        transactionDate: '2024-12-31',
        isRecurring: 1,
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final entity = recurringModel.toEntity();
      expect(entity.isRecurring, true);

      final nonRecurringEntity = entity.copyWith(isRecurring: false);
      final convertedModel = TransactionModel.fromEntity(nonRecurringEntity);
      expect(convertedModel.isRecurring, 0);
    });

    test('should maintain data through conversions', () {
      final originalEntity = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 5,
        categoryId: 10,
        type: 'transfer',
        amount: 200.0,
        description: 'Transfer',
        transactionDate: DateTime(2024, 12, 31),
        fromAccountId: 5,
        toAccountId: 7,
        notes: 'Test notes',
        tags: 'transfer,savings',
        isRecurring: false,
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = TransactionModel.fromEntity(originalEntity);
      final convertedEntity = model.toEntity();

      expect(convertedEntity.id, originalEntity.id);
      expect(convertedEntity.type, originalEntity.type);
      expect(convertedEntity.amount, originalEntity.amount);
      expect(convertedEntity.fromAccountId, originalEntity.fromAccountId);
      expect(convertedEntity.toAccountId, originalEntity.toAccountId);
    });

    test('should map is_pending field correctly', () {
      final pendingMap = {
        ...expenseMap,
        'is_pending': 1,
      };

      final model = TransactionModel.fromMap(pendingMap);
      expect(model.isPending, 1);
      final entity = model.toEntity();
      expect(entity.isPending, true);

      final confirmedMap = {
        ...expenseMap,
        'is_pending': 0,
      };
      final confirmedModel = TransactionModel.fromMap(confirmedMap);
      expect(confirmedModel.isPending, 0);
      expect(confirmedModel.toEntity().isPending, false);
    });

    test('should convert entity with isPending to model', () {
      final entity = TransactionEntity(
        userId: 1,
        accountId: 1,
        type: 'expense',
        amount: 100,
        transactionDate: DateTime.now(),
        isRecurring: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isPending: true,
      );

      final model = TransactionModel.fromEntity(entity);
      expect(model.isPending, 1);
      expect(model.toMap()['is_pending'], 1);
    });

    test('should implement Equatable correctly', () {
      final model1 = TransactionModel.fromMap(expenseMap);
      final model2 = TransactionModel.fromMap(expenseMap);

      expect(model1, model2);
      expect(model1.hashCode, model2.hashCode);
    });
  });
}
