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
}
