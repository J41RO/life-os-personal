import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';

void main() {
  group('TransactionEntity', () {
    final testDate = DateTime(2025, 1, 1);
    final transactionDate = DateTime(2024, 12, 31);

    test('should create income transaction', () {
      final entity = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 5,
        categoryId: 10,
        type: 'income',
        amount: 5000.0,
        description: 'Salary',
        transactionDate: transactionDate,
        isRecurring: true,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.type, 'income');
      expect(entity.amount, 5000.0);
      expect(entity.isIncome, true);
      expect(entity.isExpense, false);
      expect(entity.isTransfer, false);
    });

    test('should create expense transaction', () {
      final entity = TransactionEntity(
        id: 2,
        userId: 1,
        accountId: 5,
        categoryId: 15,
        type: 'expense',
        amount: 150.0,
        description: 'Groceries',
        transactionDate: transactionDate,
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.type, 'expense');
      expect(entity.isIncome, false);
      expect(entity.isExpense, true);
      expect(entity.isTransfer, false);
    });

    test('should create transfer transaction', () {
      final entity = TransactionEntity(
        id: 3,
        userId: 1,
        accountId: 5,
        type: 'transfer',
        amount: 200.0,
        description: 'Transfer between accounts',
        transactionDate: transactionDate,
        fromAccountId: 5,
        toAccountId: 7,
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.type, 'transfer');
      expect(entity.fromAccountId, 5);
      expect(entity.toAccountId, 7);
      expect(entity.isIncome, false);
      expect(entity.isExpense, false);
      expect(entity.isTransfer, true);
    });

    test('should parse tags correctly', () {
      final entity = TransactionEntity(
        userId: 1,
        accountId: 5,
        type: 'expense',
        amount: 50.0,
        transactionDate: transactionDate,
        tags: 'food, lunch, restaurant',
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final tagList = entity.tagList;
      expect(tagList.length, 3);
      expect(tagList, contains('food'));
      expect(tagList, contains('lunch'));
      expect(tagList, contains('restaurant'));
    });

    test('should handle empty tags', () {
      final entity = TransactionEntity(
        userId: 1,
        accountId: 5,
        type: 'expense',
        amount: 50.0,
        transactionDate: transactionDate,
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.tagList, isEmpty);
    });

    test('should support copyWith', () {
      final entity = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 5,
        type: 'expense',
        amount: 100.0,
        transactionDate: transactionDate,
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final copied = entity.copyWith(
        amount: 150.0,
        description: 'Updated',
        isRecurring: true,
      );

      expect(copied.id, entity.id);
      expect(copied.amount, 150.0);
      expect(copied.description, 'Updated');
      expect(copied.isRecurring, true);
      expect(copied.type, entity.type);
    });

    test('should implement Equatable correctly', () {
      final entity1 = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 5,
        type: 'income',
        amount: 1000.0,
        transactionDate: transactionDate,
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      final entity2 = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 5,
        type: 'income',
        amount: 1000.0,
        transactionDate: transactionDate,
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity1, entity2);
      expect(entity1.hashCode, entity2.hashCode);
    });

    test('should have toString', () {
      final entity = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 5,
        type: 'expense',
        amount: 99.99,
        transactionDate: transactionDate,
        isRecurring: false,
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.toString(), contains('TransactionEntity'));
      expect(entity.toString(), contains('expense'));
      expect(entity.toString(), contains('99.99'));
    });
  });
}
