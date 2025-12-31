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
}
