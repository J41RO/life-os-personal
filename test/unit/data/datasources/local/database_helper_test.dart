import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:personal_finance/core/constants/app_constants.dart';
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
  // Inicializar FFI para tests
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DatabaseHelper', () {
    late DatabaseHelper dbHelper;

    setUp(() {
      dbHelper = DatabaseHelper.instance;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('should return singleton instance', () {
      final instance1 = DatabaseHelper.instance;
      final instance2 = DatabaseHelper.instance;

      expect(identical(instance1, instance2), true);
    });

    test('database should be created and opened successfully', () async {
      final db = await dbHelper.database;

      expect(db.isOpen, true);
    });

    test('database version should be correct', () async {
      final db = await dbHelper.database;
      final version = await db.getVersion();

      expect(version, AppConstants.dbVersion);
    });

    test('should be able to close database', () async {
      final db = await dbHelper.database;
      expect(db.isOpen, true);

      await dbHelper.close();

      expect(db.isOpen, false);
    });

    test('should create new database instance after close', () async {
      final db1 = await dbHelper.database;
      await dbHelper.close();

      final db2 = await dbHelper.database;

      expect(db2.isOpen, true);
      expect(identical(db1, db2), false);
    });
  });
}
