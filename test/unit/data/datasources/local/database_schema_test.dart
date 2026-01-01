import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:personal_finance/core/constants/app_constants.dart';
import 'package:path/path.dart';

class MockPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async {
    return '.';
  }
}

void main() {
  // Inicializar FFI para tests
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Database Schema - Users Table', () {
    late DatabaseHelper dbHelper;
    late Database db;

    setUp(() async {
      // Eliminar base de datos previa para forzar _onCreate
      final dbPath = join('.', AppConstants.dbFolder, AppConstants.dbName);
      await databaseFactory.deleteDatabase(dbPath);

      dbHelper = DatabaseHelper.instance;
      db = await dbHelper.database;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('users table should exist', () async {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='users'",
      );

      expect(result.isNotEmpty, true);
      expect(result.first['name'], 'users');
    });

    test('users table should have correct columns', () async {
      final result = await db.rawQuery('PRAGMA table_info(users)');

      // Verificar que hay 7 columnas
      expect(result.length, 7);

      // Verificar cada columna
      final columns = result.map((col) => col['name'] as String).toList();
      expect(columns, contains('id'));
      expect(columns, contains('full_name'));
      expect(columns, contains('birth_date'));
      expect(columns, contains('country'));
      expect(columns, contains('currency'));
      expect(columns, contains('created_at'));
      expect(columns, contains('updated_at'));
    });

    test('users table id should be primary key', () async {
      final result = await db.rawQuery('PRAGMA table_info(users)');

      final idColumn = result.firstWhere((col) => col['name'] == 'id');
      expect(idColumn['pk'], 1); // 1 = primary key
    });

    test('users table should allow insert and select', () async {
      final testUser = {
        'full_name': 'Test User',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Insert
      final id = await db.insert('users', testUser);
      expect(id, greaterThan(0));

      // Select
      final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
      expect(result.isNotEmpty, true);
      expect(result.first['full_name'], 'Test User');
      expect(result.first['country'], 'Colombia');

      // Cleanup
      await db.delete('users', where: 'id = ?', whereArgs: [id]);
    });

    test('users table should auto-increment id', () async {
      final user1 = {
        'full_name': 'User 1',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final user2 = {
        'full_name': 'User 2',
        'birth_date': '1991-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final id1 = await db.insert('users', user1);
      final id2 = await db.insert('users', user2);

      expect(id2, greaterThan(id1));

      // Cleanup
      await db.delete('users', where: 'id IN (?, ?)', whereArgs: [id1, id2]);
    });
  });

  group('Database Schema - Accounts Table', () {
    late DatabaseHelper dbHelper;
    late Database db;

    setUp(() async {
      // Eliminar base de datos previa para forzar _onCreate
      final dbPath = join('.', AppConstants.dbFolder, AppConstants.dbName);
      await databaseFactory.deleteDatabase(dbPath);

      dbHelper = DatabaseHelper.instance;
      db = await dbHelper.database;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('accounts table should exist', () async {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='accounts'",
      );

      expect(result.isNotEmpty, true);
      expect(result.first['name'], 'accounts');
    });

    test('accounts table should have correct columns', () async {
      final result = await db.rawQuery('PRAGMA table_info(accounts)');

      // Verificar que hay 12 columnas
      expect(result.length, 12);

      // Verificar cada columna
      final columns = result.map((col) => col['name'] as String).toList();
      expect(columns, contains('id'));
      expect(columns, contains('user_id'));
      expect(columns, contains('name'));
      expect(columns, contains('type'));
      expect(columns, contains('balance'));
      expect(columns, contains('initial_balance'));
      expect(columns, contains('currency'));
      expect(columns, contains('icon'));
      expect(columns, contains('color'));
      expect(columns, contains('is_active'));
      expect(columns, contains('created_at'));
      expect(columns, contains('updated_at'));
    });

    test('accounts table id should be primary key', () async {
      final result = await db.rawQuery('PRAGMA table_info(accounts)');

      final idColumn = result.firstWhere((col) => col['name'] == 'id');
      expect(idColumn['pk'], 1);
    });

    test('accounts table should have foreign key to users', () async {
      final result = await db.rawQuery('PRAGMA foreign_key_list(accounts)');

      expect(result.isNotEmpty, true);
      expect(result.first['table'], 'users');
      expect(result.first['from'], 'user_id');
      expect(result.first['to'], 'id');
    });

    test('accounts table should allow insert and select', () async {
      // Primero crear un usuario
      final userId = await db.insert('users', {
        'full_name': 'Test User',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      final testAccount = {
        'user_id': userId,
        'name': 'Banco Test',
        'type': 'bank',
        'balance': 1000000.0,
        'initial_balance': 1000000.0,
        'currency': 'COP',
        'icon': 'bank',
        'color': '#FF5733',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Insert
      final accountId = await db.insert('accounts', testAccount);
      expect(accountId, greaterThan(0));

      // Select
      final result = await db.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [accountId],
      );

      expect(result.isNotEmpty, true);
      expect(result.first['name'], 'Banco Test');
      expect(result.first['type'], 'bank');
      expect(result.first['balance'], 1000000.0);

      // Cleanup
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);
    });

    test('accounts should be deleted when user is deleted (CASCADE)', () async {
      // Crear usuario
      final userId = await db.insert('users', {
        'full_name': 'Test User Cascade',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Crear cuenta
      final accountId = await db.insert('accounts', {
        'user_id': userId,
        'name': 'Test Account',
        'type': 'cash',
        'balance': 500.0,
        'initial_balance': 500.0,
        'currency': 'USD',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Verificar que la cuenta existe
      var accounts = await db.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [accountId],
      );
      expect(accounts.length, 1);

      // Eliminar usuario (debe eliminar cuenta por CASCADE)
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);

      // Verificar que la cuenta fue eliminada
      accounts = await db.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [accountId],
      );
      expect(accounts.length, 0);
    });
  });

  group('Database Schema - Categories Table', () {
    late DatabaseHelper dbHelper;
    late Database db;

    setUp(() async {
      // Eliminar base de datos previa para forzar _onCreate
      final dbPath = join('.', AppConstants.dbFolder, AppConstants.dbName);
      await databaseFactory.deleteDatabase(dbPath);

      dbHelper = DatabaseHelper.instance;
      db = await dbHelper.database;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('categories table should exist', () async {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='categories'",
      );

      expect(result.isNotEmpty, true);
      expect(result.first['name'], 'categories');
    });

    test('categories table should have correct columns', () async {
      final result = await db.rawQuery('PRAGMA table_info(categories)');

      // Verificar que hay 10 columnas
      expect(result.length, 10);

      // Verificar cada columna
      final columns = result.map((col) => col['name'] as String).toList();
      expect(columns, contains('id'));
      expect(columns, contains('user_id'));
      expect(columns, contains('name'));
      expect(columns, contains('type'));
      expect(columns, contains('icon'));
      expect(columns, contains('color'));
      expect(columns, contains('parent_id'));
      expect(columns, contains('is_active'));
      expect(columns, contains('created_at'));
      expect(columns, contains('updated_at'));
    });

    test('categories table id should be primary key', () async {
      final result = await db.rawQuery('PRAGMA table_info(categories)');

      final idColumn = result.firstWhere((col) => col['name'] == 'id');
      expect(idColumn['pk'], 1);
    });

    test('categories table should have foreign keys', () async {
      final result = await db.rawQuery('PRAGMA foreign_key_list(categories)');

      expect(result.length, 2); // user_id y parent_id

      // Verificar FK a users
      final userFK = result.firstWhere((fk) => fk['table'] == 'users');
      expect(userFK['from'], 'user_id');
      expect(userFK['to'], 'id');

      // Verificar FK a categories (self-reference)
      final parentFK = result.firstWhere((fk) => fk['table'] == 'categories');
      expect(parentFK['from'], 'parent_id');
      expect(parentFK['to'], 'id');
    });

    test('categories table should allow insert and select', () async {
      // Crear usuario
      final userId = await db.insert('users', {
        'full_name': 'Test User',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      final testCategory = {
        'user_id': userId,
        'name': 'Alimentación',
        'type': 'expense',
        'icon': 'restaurant',
        'color': '#FF5722',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Insert
      final categoryId = await db.insert('categories', testCategory);
      expect(categoryId, greaterThan(0));

      // Select
      final result = await db.query(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
      );

      expect(result.isNotEmpty, true);
      expect(result.first['name'], 'Alimentación');
      expect(result.first['type'], 'expense');
      expect(result.first['color'], '#FF5722');

      // Cleanup
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);
    });

    test('categories should be deleted when user is deleted (CASCADE)',
        () async {
      // Crear usuario
      final userId = await db.insert('users', {
        'full_name': 'Test User',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Crear categoría
      final categoryId = await db.insert('categories', {
        'user_id': userId,
        'name': 'Transporte',
        'type': 'expense',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Verificar que la categoría existe
      var categories = await db.query(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
      );
      expect(categories.length, 1);

      // Eliminar usuario
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);

      // Verificar que la categoría fue eliminada
      categories = await db.query(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
      );
      expect(categories.length, 0);
    });

    test('subcategory parent_id should be SET NULL when parent is deleted',
        () async {
      // Crear usuario
      final userId = await db.insert('users', {
        'full_name': 'Test User',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Crear categoría padre
      final parentId = await db.insert('categories', {
        'user_id': userId,
        'name': 'Alimentación',
        'type': 'expense',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Crear subcategoría
      final childId = await db.insert('categories', {
        'user_id': userId,
        'name': 'Restaurantes',
        'type': 'expense',
        'parent_id': parentId,
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Eliminar categoría padre
      await db.delete('categories', where: 'id = ?', whereArgs: [parentId]);

      // Verificar que subcategoría aún existe pero parent_id es NULL
      final child = await db.query(
        'categories',
        where: 'id = ?',
        whereArgs: [childId],
      );

      expect(child.length, 1);
      expect(child.first['parent_id'], null);

      // Cleanup
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);
    });
  });

  group('Database Schema - Transactions Table', () {
    late DatabaseHelper dbHelper;
    late Database db;
    late int userId;
    late int accountId1;
    late int accountId2;
    late int categoryId;

    setUp(() async {
      // Eliminar base de datos previa para forzar _onCreate
      final dbPath = join('.', AppConstants.dbFolder, AppConstants.dbName);
      await databaseFactory.deleteDatabase(dbPath);

      dbHelper = DatabaseHelper.instance;
      db = await dbHelper.database;

      // Crear datos de prueba
      userId = await db.insert('users', {
        'full_name': 'Test User',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      accountId1 = await db.insert('accounts', {
        'user_id': userId,
        'name': 'Cuenta 1',
        'type': 'bank',
        'balance': 1000.0,
        'initial_balance': 1000.0,
        'currency': 'COP',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      accountId2 = await db.insert('accounts', {
        'user_id': userId,
        'name': 'Cuenta 2',
        'type': 'cash',
        'balance': 500.0,
        'initial_balance': 500.0,
        'currency': 'COP',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      categoryId = await db.insert('categories', {
        'user_id': userId,
        'name': 'Alimentación',
        'type': 'expense',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    });

    tearDown(() async {
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);
      await dbHelper.close();
    });

    test('transactions table should exist', () async {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='transactions'",
      );

      expect(result.isNotEmpty, true);
      expect(result.first['name'], 'transactions');
    });

    test('transactions table should have correct columns', () async {
      final result = await db.rawQuery('PRAGMA table_info(transactions)');

      // Verificar que hay 15 columnas
      expect(result.length, 15);

      final columns = result.map((col) => col['name'] as String).toList();
      expect(columns, contains('id'));
      expect(columns, contains('user_id'));
      expect(columns, contains('account_id'));
      expect(columns, contains('category_id'));
      expect(columns, contains('type'));
      expect(columns, contains('amount'));
      expect(columns, contains('description'));
      expect(columns, contains('transaction_date'));
      expect(columns, contains('from_account_id'));
      expect(columns, contains('to_account_id'));
      expect(columns, contains('notes'));
      expect(columns, contains('tags'));
      expect(columns, contains('is_recurring'));
      expect(columns, contains('created_at'));
      expect(columns, contains('updated_at'));
    });

    test('transactions table id should be primary key', () async {
      final result = await db.rawQuery('PRAGMA table_info(transactions)');

      final idColumn = result.firstWhere((col) => col['name'] == 'id');
      expect(idColumn['pk'], 1);
    });

    test('transactions table should have foreign keys', () async {
      final result = await db.rawQuery('PRAGMA foreign_key_list(transactions)');

      expect(result.length, 5); // 5 FKs

      // Verificar FK a users
      final userFK = result.where((fk) => fk['table'] == 'users').toList();
      expect(userFK.length, 1);
      expect(userFK.first['from'], 'user_id');

      // Verificar FKs a accounts
      final accountFKs =
          result.where((fk) => fk['table'] == 'accounts').toList();
      expect(
          accountFKs.length, 3); // account_id, from_account_id, to_account_id
      // Nota: SQLite devuelve una fila por constraint. Si hay múltiples constraints a la misma tabla con diferentes columnas, son filas diferentes.

      // Verificar FK a categories
      final categoryFK =
          result.where((fk) => fk['table'] == 'categories').toList();
      expect(categoryFK.length, 1);
    });

    test('should insert and select expense transaction', () async {
      final expense = {
        'user_id': userId,
        'account_id': accountId1,
        'category_id': categoryId,
        'type': 'expense',
        'amount': 50.0,
        'description': 'Compra supermercado',
        'transaction_date': '2024-12-31',
        'is_recurring': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final id = await db.insert('transactions', expense);
      expect(id, greaterThan(0));

      final result =
          await db.query('transactions', where: 'id = ?', whereArgs: [id]);
      expect(result.first['type'], 'expense');
      expect(result.first['amount'], 50.0);
      expect(result.first['description'], 'Compra supermercado');
    });

    test('should insert and select income transaction', () async {
      final income = {
        'user_id': userId,
        'account_id': accountId1,
        'category_id': categoryId,
        'type': 'income',
        'amount': 5000.0,
        'description': 'Salario',
        'transaction_date': '2024-12-31',
        'is_recurring': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final id = await db.insert('transactions', income);
      expect(id, greaterThan(0));

      final result =
          await db.query('transactions', where: 'id = ?', whereArgs: [id]);
      expect(result.first['type'], 'income');
      expect(result.first['amount'], 5000.0);
      expect(result.first['is_recurring'], 1);
    });

    test('should insert and select transfer transaction', () async {
      final transfer = {
        'user_id': userId,
        'account_id': accountId1,
        'type': 'transfer',
        'amount': 200.0,
        'description': 'Transferencia entre cuentas',
        'transaction_date': '2024-12-31',
        'from_account_id': accountId1,
        'to_account_id': accountId2,
        'is_recurring': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final id = await db.insert('transactions', transfer);
      expect(id, greaterThan(0));

      final result =
          await db.query('transactions', where: 'id = ?', whereArgs: [id]);
      expect(result.first['type'], 'transfer');
      expect(result.first['from_account_id'], accountId1);
      expect(result.first['to_account_id'], accountId2);
    });

    test('transactions should be deleted when user is deleted (CASCADE)',
        () async {
      final transactionId = await db.insert('transactions', {
        'user_id': userId,
        'account_id': accountId1,
        'category_id': categoryId,
        'type': 'expense',
        'amount': 100.0,
        'description': 'Test',
        'transaction_date': '2024-12-31',
        'is_recurring': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Verificar que existe
      var transactions = await db
          .query('transactions', where: 'id = ?', whereArgs: [transactionId]);
      expect(transactions.length, 1);

      // Eliminar usuario
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);

      // Verificar que la transacción fue eliminada
      transactions = await db
          .query('transactions', where: 'id = ?', whereArgs: [transactionId]);
      expect(transactions.length, 0);
    });

    test('category_id should be SET NULL when category is deleted', () async {
      final transactionId = await db.insert('transactions', {
        'user_id': userId,
        'account_id': accountId1,
        'category_id': categoryId,
        'type': 'expense',
        'amount': 75.0,
        'description': 'Test category deletion',
        'transaction_date': '2024-12-31',
        'is_recurring': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Eliminar categoría
      await db.delete('categories', where: 'id = ?', whereArgs: [categoryId]);

      // Verificar que transaction aún existe pero category_id es NULL
      final result = await db
          .query('transactions', where: 'id = ?', whereArgs: [transactionId]);
      expect(result.length, 1);
      expect(result.first['category_id'], null);
    });
  });

  group('Database Schema - Budgets Table', () {
    late DatabaseHelper dbHelper;
    late Database db;
    late int userId;
    late int categoryId;

    setUp(() async {
      // Eliminar base de datos previa para forzar _onCreate
      final dbPath = join('.', AppConstants.dbFolder, AppConstants.dbName);
      await databaseFactory.deleteDatabase(dbPath);

      dbHelper = DatabaseHelper.instance;
      db = await dbHelper.database;

      // Crear datos de prueba
      userId = await db.insert('users', {
        'full_name': 'Test User',
        'birth_date': '1990-01-01',
        'country': 'Colombia',
        'currency': 'COP',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      categoryId = await db.insert('categories', {
        'user_id': userId,
        'name': 'Alimentación',
        'type': 'expense',
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    });

    tearDown(() async {
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);
      await dbHelper.close();
    });

    test('budgets table should exist', () async {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='budgets'",
      );

      expect(result.isNotEmpty, true);
      expect(result.first['name'], 'budgets');
    });

    test('budgets table should have correct columns', () async {
      final result = await db.rawQuery('PRAGMA table_info(budgets)');

      // Verificar que hay 10 columnas
      expect(result.length, 10);

      final columns = result.map((col) => col['name'] as String).toList();
      expect(columns, contains('id'));
      expect(columns, contains('user_id'));
      expect(columns, contains('category_id'));
      expect(columns, contains('amount'));
      expect(columns, contains('period_month'));
      expect(columns, contains('period_year'));
      expect(columns, contains('spent'));
      expect(columns, contains('is_active'));
      expect(columns, contains('created_at'));
      expect(columns, contains('updated_at'));
    });

    test('budgets table id should be primary key', () async {
      final result = await db.rawQuery('PRAGMA table_info(budgets)');

      final idColumn = result.firstWhere((col) => col['name'] == 'id');
      expect(idColumn['pk'], 1);
    });

    test('budgets table should have foreign keys', () async {
      final result = await db.rawQuery('PRAGMA foreign_key_list(budgets)');

      expect(result.length, 2); // user_id y category_id

      // Verificar FK a users
      final userFK = result.firstWhere((fk) => fk['table'] == 'users');
      expect(userFK['from'], 'user_id');
      expect(userFK['to'], 'id');

      // Verificar FK a categories
      final categoryFK = result.firstWhere((fk) => fk['table'] == 'categories');
      expect(categoryFK['from'], 'category_id');
      expect(categoryFK['to'], 'id');
    });

    test('should insert and select budget', () async {
      final budget = {
        'user_id': userId,
        'category_id': categoryId,
        'amount': 500.0,
        'period_month': 1,
        'period_year': 2025,
        'spent': 0.0,
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final id = await db.insert('budgets', budget);
      expect(id, greaterThan(0));

      final result =
          await db.query('budgets', where: 'id = ?', whereArgs: [id]);
      expect(result.first['amount'], 500.0);
      expect(result.first['period_month'], 1);
      expect(result.first['period_year'], 2025);
      expect(result.first['spent'], 0.0);
    });

    test('should update spent amount', () async {
      final budgetId = await db.insert('budgets', {
        'user_id': userId,
        'category_id': categoryId,
        'amount': 500.0,
        'period_month': 1,
        'period_year': 2025,
        'spent': 0.0,
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Simular gasto
      await db.update(
        'budgets',
        {'spent': 150.0},
        where: 'id = ?',
        whereArgs: [budgetId],
      );

      final result =
          await db.query('budgets', where: 'id = ?', whereArgs: [budgetId]);
      expect(result.first['spent'], 150.0);
    });

    test('budgets should be deleted when user is deleted (CASCADE)', () async {
      final budgetId = await db.insert('budgets', {
        'user_id': userId,
        'category_id': categoryId,
        'amount': 500.0,
        'period_month': 1,
        'period_year': 2025,
        'spent': 0.0,
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Verificar que existe
      var budgets =
          await db.query('budgets', where: 'id = ?', whereArgs: [budgetId]);
      expect(budgets.length, 1);

      // Eliminar usuario
      await db.delete('users', where: 'id = ?', whereArgs: [userId]);

      // Verificar que el presupuesto fue eliminado
      budgets =
          await db.query('budgets', where: 'id = ?', whereArgs: [budgetId]);
      expect(budgets.length, 0);
    });

    test('budgets should be deleted when category is deleted (CASCADE)',
        () async {
      final budgetId = await db.insert('budgets', {
        'user_id': userId,
        'category_id': categoryId,
        'amount': 500.0,
        'period_month': 1,
        'period_year': 2025,
        'spent': 0.0,
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Eliminar categoría
      await db.delete('categories', where: 'id = ?', whereArgs: [categoryId]);

      // Verificar que el presupuesto fue eliminado
      final budgets =
          await db.query('budgets', where: 'id = ?', whereArgs: [budgetId]);
      expect(budgets.length, 0);
    });

    test('should enforce unique constraint on user_id, category_id, period',
        () async {
      final budget = {
        'user_id': userId,
        'category_id': categoryId,
        'amount': 500.0,
        'period_month': 1,
        'period_year': 2025,
        'spent': 0.0,
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Insertar primer presupuesto
      await db.insert('budgets', budget);

      // Intentar insertar duplicado (mismo user, category, periodo)
      try {
        await db.insert('budgets', budget);
        fail('Should have thrown unique constraint violation');
      } catch (e) {
        expect(e.toString(), contains('UNIQUE constraint failed'));
      }
    });
  });
}
