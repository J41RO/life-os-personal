import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/data/repositories/transaction_repository_impl.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:dio/dio.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'transaction_repository_impl_test.mocks.dart';

@GenerateMocks([Dio])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TransactionRepositoryImpl repository;
  late DatabaseHelper dbHelper;
  late Database db;
  late MockDio mockDio; // Add mockDio
  late int testUserId;
  late int testAccountId;
  late int testCategoryId;

  setUpAll(() {
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
  });

  setUp(() async {
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    dbHelper = DatabaseHelper.instance;
    // Ensure we start with a fresh database but using the helper's initialization
    try {
      // We need to re-open/reset because inMemory might persist in the same process
      // if we don't close it, but since we are closing in tearDown, initDatabase will create a new one.
      // However, with inMemoryDatabasePath, every openDatabase call with that path *might* be shared if not closed.
      // We rely on tearDown closing it.
    } catch (_) {}

    db = await dbHelper.database;
    mockDio = MockDio(); // Initialize mock
    repository = TransactionRepositoryImpl(
      databaseHelper: dbHelper,
      dio: mockDio,
    );

    // Crear usuario de prueba
    testUserId = await db.insert('users', {
      'full_name': 'Test User',
      'birth_date': '1990-01-01',
      'country': 'Colombia',
      'currency': 'COP',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Crear cuenta de prueba
    testAccountId = await db.insert('accounts', {
      'user_id': testUserId,
      'name': 'Test Account',
      'type': 'bank',
      'balance': 1000.0,
      'initial_balance': 1000.0,
      'currency': 'COP',
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Crear categoría de prueba
    testCategoryId = await db.insert('categories', {
      'user_id': testUserId,
      'name': 'Test Category',
      'type': 'expense',
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  });

  tearDown(() async {
    await dbHelper.close();
    DatabaseHelper.setTestDatabasePath(null);
  });

  group('TransactionRepositoryImpl', () {
    final testTransaction = TransactionEntity(
      userId: 1, // Will be updated in tests
      accountId: 1, // Will be updated
      categoryId: 1, // Will be updated
      type: 'expense',
      amount: 100.0,
      description: 'Test expense',
      transactionDate: DateTime(2025, 1, 1),
      isRecurring: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should create expense transaction successfully', () async {
      final transactionToCreate = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
      );

      final result = await repository.createTransaction(transactionToCreate);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transaction) {
          expect(transaction.id, isNotNull);
          expect(transaction.type, 'expense');
          expect(transaction.amount, 100.0);
        },
      );
    });

    test('should create income transaction successfully', () async {
      final incomeTransaction = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        type: 'income',
        amount: 5000.0,
      );

      final result = await repository.createTransaction(incomeTransaction);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transaction) {
          expect(transaction.type, 'income');
          expect(transaction.amount, 5000.0);
        },
      );
    });

    test('should create transfer transaction successfully', () async {
      // Crear segunda cuenta para transfer
      final secondAccountId = await db.insert('accounts', {
        'user_id': testUserId,
        'name': 'Second Account',
        'type': 'cash',
        'balance': 500.0,
        'initial_balance': 500.0,
        'currency': 'COP',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      final transferTransaction = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: null,
        type: 'transfer',
        amount: 200.0,
        fromAccountId: testAccountId,
        toAccountId: secondAccountId,
      );

      final result = await repository.createTransaction(transferTransaction);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transaction) {
          expect(transaction.type, 'transfer');
          expect(transaction.fromAccountId, testAccountId);
          expect(transaction.toAccountId, secondAccountId);
        },
      );
    });

    test('should get transaction by id successfully', () async {
      final transactionToCreate = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
      );

      final createResult =
          await repository.createTransaction(transactionToCreate);
      final createdTransaction =
          createResult.getOrElse(() => throw Exception());

      final result = await repository.getTransaction(createdTransaction.id!);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transaction) {
          expect(transaction.id, createdTransaction.id);
          expect(transaction.amount, 100.0);
        },
      );
    });

    test('should return failure when transaction not found', () async {
      final result = await repository.getTransaction(9999);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (transaction) => fail('Should not return transaction'),
      );
    });

    test('should update transaction successfully', () async {
      final transactionToCreate = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
      );

      final createResult =
          await repository.createTransaction(transactionToCreate);
      final createdTransaction =
          createResult.getOrElse(() => throw Exception());

      final updatedTransaction = createdTransaction.copyWith(amount: 150.0);
      final result = await repository.updateTransaction(updatedTransaction);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transaction) => expect(transaction.amount, 150.0),
      );
    });

    test('should return failure when updating transaction without id',
        () async {
      final result = await repository.updateTransaction(testTransaction);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (transaction) => fail('Should not return transaction'),
      );
    });

    test('should delete transaction successfully', () async {
      final transactionToCreate = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
      );

      final createResult =
          await repository.createTransaction(transactionToCreate);
      final createdTransaction =
          createResult.getOrElse(() => throw Exception());

      final result = await repository.deleteTransaction(createdTransaction.id!);

      expect(result.isRight(), true);

      final getResult = await repository.getTransaction(createdTransaction.id!);
      expect(getResult.isLeft(), true);
    });

    test('should return failure when deleting non-existent transaction',
        () async {
      final result = await repository.deleteTransaction(9999);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (_) => {},
      );
    });

    test('should get transactions by user', () async {
      final transaction1 = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        amount: 100.0,
      );
      final transaction2 = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        amount: 200.0,
      );

      await repository.createTransaction(transaction1);
      // Small delay to ensure order in some DB implementations if timestamp precision is low
      await Future.delayed(const Duration(milliseconds: 10));
      await repository.createTransaction(transaction2);

      final result = await repository.getTransactionsByUser(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) {
          expect(transactions.length, 2);
          expect(transactions.any((t) => t.amount == 100.0), true);
          expect(transactions.any((t) => t.amount == 200.0), true);
        },
      );
    });

    test('should get transactions by account', () async {
      final transactionToCreate = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
      );

      await repository.createTransaction(transactionToCreate);

      final result = await repository.getTransactionsByAccount(testAccountId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) {
          expect(transactions.length, 1);
          expect(transactions.first.accountId, testAccountId);
        },
      );
    });

    test('should get transactions by category', () async {
      final transactionToCreate = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
      );

      await repository.createTransaction(transactionToCreate);

      final result = await repository.getTransactionsByCategory(testCategoryId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) {
          expect(transactions.length, 1);
          expect(transactions.first.categoryId, testCategoryId);
        },
      );
    });

    test('should get transactions by type', () async {
      final expenseTransaction = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        type: 'expense',
      );
      final incomeTransaction = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        type: 'income',
      );

      await repository.createTransaction(expenseTransaction);
      await repository.createTransaction(incomeTransaction);

      final result =
          await repository.getTransactionsByType(testUserId, 'expense');

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) {
          expect(transactions.length, 1);
          expect(transactions.first.type, 'expense');
        },
      );
    });

    test('should get transactions by date range', () async {
      final transaction1 = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        transactionDate: DateTime(2025, 1, 15),
      );
      final transaction2 = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        transactionDate: DateTime(2025, 1, 25),
      );
      final transaction3 = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        transactionDate: DateTime(2025, 2, 5),
      );

      await repository.createTransaction(transaction1);
      await repository.createTransaction(transaction2);
      await repository.createTransaction(transaction3);

      final result = await repository.getTransactionsByDateRange(
        testUserId,
        DateTime(2025, 1, 1),
        DateTime(2025, 1, 31),
      );

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) {
          expect(transactions.length, 2);
          expect(
            transactions.every(
              (t) =>
                  t.transactionDate.isAfter(DateTime(2024, 12, 31)) &&
                  t.transactionDate.isBefore(DateTime(2025, 2, 1)),
            ),
            true,
          );
        },
      );
    });

    test('should get recurring transactions', () async {
      final recurringTransaction = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        isRecurring: true,
      );
      final nonRecurringTransaction = testTransaction.copyWith(
        userId: testUserId,
        accountId: testAccountId,
        categoryId: testCategoryId,
        isRecurring: false,
      );

      await repository.createTransaction(recurringTransaction);
      await repository.createTransaction(nonRecurringTransaction);

      final result = await repository.getRecurringTransactions(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) {
          expect(transactions.length, 1);
          expect(transactions.first.isRecurring, true);
        },
      );
    });

    test('should return empty list when no transactions exist', () async {
      final result = await repository.getTransactionsByUser(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (transactions) => expect(transactions, isEmpty),
      );
    });
  });

  group('getExchangeRate', () {
    test('should return 1.0 when currencies are the same', () async {
      final result = await repository.getExchangeRate(from: 'USD', to: 'USD');

      expect(result.isRight(), true);
      expect(result.getOrElse(() => 0.0), 1.0);
    });

    test('should return direct rate when API succeeds', () async {
      when(mockDio.get(
        any,
        queryParameters: anyNamed('queryParameters'),
      )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ''),
            statusCode: 200,
            data: {
              'rates': {'COP': 4000.0}
            },
          ));

      final result = await repository.getExchangeRate(from: 'USD', to: 'COP');

      expect(result.isRight(), true);
      expect(result.getOrElse(() => 0.0), 4000.0);
    });

    test('should try inverse rate when direct fails with 404', () async {
      // First call fails with 404
      when(mockDio.get(
        any,
        queryParameters:
            argThat(containsPair('from', 'COP'), named: 'queryParameters'),
      )).thenThrow(DioException(
        requestOptions: RequestOptions(path: ''),
        response: Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 404,
        ),
        type: DioExceptionType.badResponse,
      ));

      // Second call (inverse) succeeds
      when(mockDio.get(
        any,
        queryParameters:
            argThat(containsPair('from', 'USD'), named: 'queryParameters'),
      )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ''),
            statusCode: 200,
            data: {
              'rates': {'COP': 4000.0}
            },
          )); // 1 USD = 4000 COP

      final result = await repository.getExchangeRate(from: 'COP', to: 'USD');

      expect(result.isRight(), true);
      // Inverse rate: 1 / 4000 = 0.00025
      expect(result.getOrElse(() => 0.0), 0.00025);
    });
  });
}

class MockPathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async {
    return '.';
  }

  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '.';
  }
}
