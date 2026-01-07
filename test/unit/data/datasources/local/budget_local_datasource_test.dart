import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:personal_finance/data/datasources/budget_local_datasource.dart';
import 'package:personal_finance/data/models/budget_model.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async {
    return '.';
  }
}

void main() {
  late DatabaseHelper databaseHelper;
  late BudgetLocalDataSourceImpl dataSource;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    databaseHelper = DatabaseHelper.instance;

    // Force a fresh DB if possible or just clear tables
    // Since we use inMemoryDatabasePath, we might need to close and reopen to clear?
    // Or just delete tables.
    // Actually, DatabaseHelper singleton might already have an open DB from previous test if in same process.
    // We should close it first if it's open.
    await databaseHelper.close();

    // Now get database (re-opens)
    final db = await databaseHelper.database;
    // With in-memory, it usually starts empty if opened fresh?
    // If not, clear tables.
    await db.execute('DELETE FROM budgets');
    await db.execute('DELETE FROM transactions');
    await db.execute('DELETE FROM categories');
    await db.execute('DELETE FROM accounts');
    await db.execute('DELETE FROM users');

    dataSource = BudgetLocalDataSourceImpl(databaseHelper: databaseHelper);
  });

  tearDown(() async {
    await databaseHelper.close();
    DatabaseHelper.setTestDatabasePath(null);
  });

  test('Spent amount should only include transactions of the same category',
      () async {
    final db = await databaseHelper.database;
    final userId = 1;
    final accountId = 1;
    final year = 2026;
    final month = 1;

    // 1. Setup Data
    await db.insert('users', {
      'id': userId,
      'full_name': 'Test User',
      'birth_date': '1990-01-01',
      'country': 'CO',
      'currency': 'COP',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });

    await db.insert('accounts', {
      'id': accountId,
      'user_id': userId,
      'name': 'Cash',
      'type': 'cash',
      'balance': 0.0,
      'initial_balance': 0.0,
      'currency': 'COP',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });

    // Categories
    final catFoodId = await db.insert('categories', {
      'user_id': userId,
      'name': 'Food',
      'type': 'expense',
      'icon': 'food',
      'color': '#FFFFFF',
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });
    final catMiscId = await db.insert('categories', {
      'user_id': userId,
      'name': 'Misc',
      'type': 'expense',
      'icon': 'misc',
      'color': '#000000',
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });

    // Budget for Food (120,000)
    await dataSource.createBudget(BudgetModel(
      userId: userId,
      categoryId: catFoodId,
      amount: 120000,
      month: month,
      year: year,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));

    // Transaction 1: Food (20,000) - Should match
    await db.insert('transactions', {
      'user_id': userId,
      'account_id': accountId,
      'category_id': catFoodId,
      'amount': 20000.0,
      'type': 'expense',
      'transaction_date': '2026-01-10T10:00:00.000',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Transaction 2: Misc (50,000) - Should NOT match
    await db.insert('transactions', {
      'user_id': userId,
      'account_id': accountId,
      'category_id': catMiscId,
      'amount': 50000.0,
      'type': 'expense',
      'transaction_date': '2026-01-12T10:00:00.000',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // 2. Act
    final budgets = await dataSource.getMonthlyBudgets(userId, year, month);

    // 3. Assert
    expect(budgets.length, 1);
    final foodBudget = budgets.first;

    expect(foodBudget.categoryId, catFoodId);
    expect(foodBudget.amount, 120000);
    // Correct spent should be ONLY 20,000. If it were 70,000, the user's assumption would be right.
    // The user's issue is they expect 50k+20k but get 0 or partial.
    // Actually in the user case, they got 0. Wait, they got 0 spent.
    // If they got 0 spent, maybe the category ID was totally different.
    expect(foodBudget.spent, 20000.0);
  });

  test('Spent amount should be 0 if no transactions match category', () async {
    final db = await databaseHelper.database;
    final userId = 1;
    final accountId = 1;
    final year = 2026;
    final month = 1;

    // 1. Setup Data
    await db.insert('users', {
      'id': userId,
      'full_name': 'Test User',
      'birth_date': '1990-01-01',
      'country': 'CO',
      'currency': 'COP',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });

    await db.insert('accounts', {
      'id': accountId,
      'user_id': userId,
      'name': 'Cash',
      'type': 'cash',
      'balance': 0.0,
      'initial_balance': 0.0,
      'currency': 'COP',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });
    final catFoodId = await db.insert('categories', {
      'user_id': userId,
      'name': 'Food',
      'type': 'expense',
      'icon': 'food',
      'color': '#FFFFFF',
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });

    await dataSource.createBudget(BudgetModel(
      userId: userId,
      categoryId: catFoodId,
      amount: 10000,
      month: month,
      year: year,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));

    // Transaction in DIFFERENT category
    final catOtherId = await db.insert('categories', {
      'user_id': userId,
      'name': 'Other',
      'type': 'expense',
      'icon': 'other',
      'color': '#000000',
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String()
    });

    await db.insert('transactions', {
      'user_id': userId,
      'account_id': accountId,
      'category_id': catOtherId,
      'amount': 5000.0,
      'type': 'expense',
      'transaction_date': '2026-01-10T10:00:00.000',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // 2. Act
    final budgets = await dataSource.getMonthlyBudgets(userId, year, month);

    // 3. Assert
    expect(budgets.first.spent, 0.0);
  });
}
