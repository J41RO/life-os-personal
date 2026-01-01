import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/data/repositories/account_repository_impl.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AccountRepositoryImpl repository;
  late DatabaseHelper dbHelper;
  late Database db;
  late int testUserId;

  setUpAll(() {
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dbHelper = DatabaseHelper.instance;
    // Reset DB state
    try {
      db = await dbHelper.database;
      await db.delete('accounts');
      await db.delete('users');
    } catch (_) {}

    repository = AccountRepositoryImpl(databaseHelper: dbHelper);

    // Create a user for foreign key constraints
    testUserId = await db.insert('users', {
      'full_name': 'Test User',
      'birth_date': '1990-01-01',
      'country': 'Colombia',
      'currency': 'COP',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  });

  tearDown(() async {
    try {
      final db = await dbHelper.database;
      await db.delete('accounts');
      await db.delete('users');
    } catch (_) {}
  });

  group('AccountRepositoryImpl', () {
    final testAccount = AccountEntity(
      userId: 1, // Will be updated with testUserId
      name: 'Banco Test',
      type: 'bank',
      balance: 1000.0,
      initialBalance: 1000.0,
      currency: 'COP',
      icon: 'bank',
      color: '#FF5733',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should create account successfully', () async {
      final accountToCreate = testAccount.copyWith(userId: testUserId);
      final result = await repository.createAccount(accountToCreate);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (account) {
          expect(account.id, isNotNull);
          expect(account.name, testAccount.name);
          expect(account.balance, testAccount.balance);
        },
      );
    });

    test('should get account by id successfully', () async {
      final accountToCreate = testAccount.copyWith(userId: testUserId);
      final createResult = await repository.createAccount(accountToCreate);
      final createdAccount =
          createResult.getOrElse(() => throw Exception('Failed to create'));

      final result = await repository.getAccount(createdAccount.id!);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (account) {
          expect(account.id, createdAccount.id);
          expect(account.name, testAccount.name);
        },
      );
    });

    test('should return failure when account not found', () async {
      final result = await repository.getAccount(9999);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (account) => fail('Should not return account'),
      );
    });

    test('should update account successfully', () async {
      final accountToCreate = testAccount.copyWith(userId: testUserId);
      final createResult = await repository.createAccount(accountToCreate);
      final createdAccount =
          createResult.getOrElse(() => throw Exception('Failed to create'));

      final updatedAccount = createdAccount.copyWith(
        name: 'Updated Account',
        balance: 2000.0,
      );
      final result = await repository.updateAccount(updatedAccount);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (account) {
          expect(account.name, 'Updated Account');
          expect(account.balance, 2000.0);
        },
      );
    });

    test('should return failure when updating account without id', () async {
      final result = await repository.updateAccount(testAccount);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (account) => fail('Should not return account'),
      );
    });

    test('should delete account successfully', () async {
      final accountToCreate = testAccount.copyWith(userId: testUserId);
      final createResult = await repository.createAccount(accountToCreate);
      final createdAccount =
          createResult.getOrElse(() => throw Exception('Failed to create'));

      final result = await repository.deleteAccount(createdAccount.id!);

      expect(result.isRight(), true);

      final getResult = await repository.getAccount(createdAccount.id!);
      expect(getResult.isLeft(), true);
    });

    test('should return failure when deleting non-existent account', () async {
      final result = await repository.deleteAccount(9999);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (_) => {},
      );
    });

    test('should get accounts by user', () async {
      final account1 =
          testAccount.copyWith(userId: testUserId, name: 'Account 1');
      final account2 =
          testAccount.copyWith(userId: testUserId, name: 'Account 2');

      await repository.createAccount(account1);
      await repository.createAccount(account2);

      final result = await repository.getAccountsByUser(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (accounts) {
          expect(accounts.length, 2);
          expect(accounts.any((a) => a.name == 'Account 1'), true);
          expect(accounts.any((a) => a.name == 'Account 2'), true);
        },
      );
    });

    test('should get active accounts only', () async {
      final activeAccount = testAccount.copyWith(
        userId: testUserId,
        name: 'Active',
        isActive: true,
      );
      final inactiveAccount = testAccount.copyWith(
        userId: testUserId,
        name: 'Inactive',
        isActive: false,
      );

      await repository.createAccount(activeAccount);
      await repository.createAccount(inactiveAccount);

      final result = await repository.getActiveAccounts(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (accounts) {
          expect(accounts.length, 1);
          expect(accounts.first.name, 'Active');
          expect(accounts.first.isActive, true);
        },
      );
    });

    test('should update account balance', () async {
      final accountToCreate = testAccount.copyWith(userId: testUserId);
      final createResult = await repository.createAccount(accountToCreate);
      final createdAccount =
          createResult.getOrElse(() => throw Exception('Failed to create'));

      final result = await repository.updateBalance(createdAccount.id!, 1500.0);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (account) {
          expect(account.balance, 1500.0);
          expect(account.id, createdAccount.id);
        },
      );
    });

    test('should return empty list when user has no accounts', () async {
      final result = await repository.getAccountsByUser(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (accounts) => expect(accounts, isEmpty),
      );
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
