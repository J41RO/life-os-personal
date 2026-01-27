import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/data/repositories/debt_repository_impl.dart';
import 'package:personal_finance/domain/entities/debt_entity.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

// Mock PathProvider
class MockPathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async => '.';
  @override
  Future<String?> getApplicationDocumentsPath() async => '.';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DebtRepositoryImpl repository;
  late DatabaseHelper dbHelper;
  late Database db;
  late int testUserId;

  setUpAll(() {
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
  });

  setUp(() async {
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    // Force re-init helper to ensure fresh DB context if needed,
    // though inMemory usually persists per connection.
    // For simpilicity in this test setup:
    dbHelper = DatabaseHelper.instance;
    db = await dbHelper.database;

    // Clear tables or rely on fresh in-memory if possible.
    // Since singleton, might need manual clear if tests share process.
    await db.delete('debts');
    await db.delete('users');

    repository = DebtRepositoryImpl(databaseHelper: dbHelper);

    // Create Test User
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
    final db = await dbHelper.database;
    await db.close();
    DatabaseHelper.setTestDatabasePath(null);
  });

  group('DebtRepositoryImpl', () {
    final testDebt = DebtEntity(
      userId: 1, // updated in tests
      type: 'borrow',
      amount: 1000.0,
      currentBalance: 1000.0,
      dueDate: DateTime(2025, 12, 31),
      contactName: 'Bank',
      description: 'Test Loan',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should create debt successfully', () async {
      final debtToCreate = testDebt.copyWith(userId: testUserId);

      final result = await repository.createDebt(debtToCreate);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (debt) {
          expect(debt.id, isNotNull);
          expect(debt.amount, 1000.0);
          expect(debt.contactName, 'Bank');
        },
      );
    });

    test('should get debts by user', () async {
      final debt1 =
          testDebt.copyWith(userId: testUserId, contactName: 'Debt 1');
      final debt2 =
          testDebt.copyWith(userId: testUserId, contactName: 'Debt 2');

      await repository.createDebt(debt1);
      await repository.createDebt(debt2);

      final result = await repository.getDebts(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (debts) {
          expect(debts.length, 2);
          expect(debts.any((d) => d.contactName == 'Debt 1'), true);
          expect(debts.any((d) => d.contactName == 'Debt 2'), true);
        },
      );
    });

    test('should update debt successfully', () async {
      final debtToCreate = testDebt.copyWith(userId: testUserId);
      final createResult = await repository.createDebt(debtToCreate);
      final createdDebt = createResult.getOrElse(() => throw Exception());

      final updatedDebt = createdDebt.copyWith(currentBalance: 500.0);

      final result = await repository.updateDebt(updatedDebt);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (debt) {
          expect(debt.currentBalance, 500.0);
        },
      );

      // Verify in DB
      final getResult = await repository.getDebt(createdDebt.id!);
      getResult.fold(
        (f) => fail('Should find debt'),
        (d) => expect(d.currentBalance, 500.0),
      );
    });

    test('should delete debt successfully', () async {
      final debtToCreate = testDebt.copyWith(userId: testUserId);
      final createResult = await repository.createDebt(debtToCreate);
      final createdDebt = createResult.getOrElse(() => throw Exception());

      final result = await repository.deleteDebt(createdDebt.id!);

      expect(result.isRight(), true);

      final getResult = await repository.getDebt(createdDebt.id!);
      expect(getResult.isLeft(), true);
    });
  });
}
