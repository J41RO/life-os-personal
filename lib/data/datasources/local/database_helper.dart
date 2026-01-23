import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart' as core_error;

/// Helper singleton para gestionar la base de datos SQLite
///
/// Responsabilidades:
/// - Crear y mantener conexión única a la DB
/// - Gestionar migrations entre versiones
/// - Proporcionar acceso thread-safe a la DB
class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _database;

  // Constructor privado para singleton
  DatabaseHelper._();

  /// Obtener instancia única del helper
  static DatabaseHelper get instance {
    _instance ??= DatabaseHelper._();
    return _instance!;
  }

  /// Obtener la base de datos (lazy initialization)
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  /// Obtener ruta de base de datos para pruebas
  static String? _testPath;

  /// Obtener la ruta absoluta del archivo de base de datos
  Future<String> getDatabasePath() async {
    if (_testPath != null) return _testPath!;

    final appDir = await getApplicationSupportDirectory();
    return join(
      appDir.path,
      AppConstants.dbFolder,
      AppConstants.dbName,
    );
  }

  /// Establecer ruta de base de datos para pruebas
  static void setTestDatabasePath(String? path) {
    _testPath = path;
  }

  /// Inicializar la base de datos
  Future<Database> _initDatabase() async {
    try {
      // Inicializar FFI para Windows
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;

      // Usar ruta de prueba si está definida
      if (_testPath != null) {
        return await openDatabase(
          _testPath!,
          version: AppConstants.dbVersion,
          onConfigure: _onConfigure,
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        );
      }

      // Obtener ruta para almacenar la DB
      final appDir = await getApplicationSupportDirectory();
      final dbPath = join(
        appDir.path,
        AppConstants.dbFolder,
        AppConstants.dbName,
      );

      // Abrir/crear base de datos
      return await openDatabase(
        dbPath,
        version: 14, // Incremented for rollover
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      throw core_error.DatabaseException('Failed to initialize database: $e');
    }
  }

  /// Configuración inicial de la base de datos (se ejecuta en cada apertura)
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Crear schema inicial (se ejecuta solo en primera creación)
  Future<void> _onCreate(Database db, int version) async {
    // Habilitar foreign keys
    await db.execute('PRAGMA foreign_keys = ON');

    // Crear tabla users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        birth_date TEXT NOT NULL,
        country TEXT NOT NULL,
        currency TEXT NOT NULL,
        is_budget_alerts_enabled INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Crear tabla accounts
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0.0,
        initial_balance REAL NOT NULL DEFAULT 0.0,
        currency TEXT NOT NULL,
        icon TEXT,
        color TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Crear tabla categories
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon TEXT,
        color TEXT,
        parent_id INTEGER,
        is_active INTEGER NOT NULL DEFAULT 1,
        display_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL
      )
    ''');

    // Crear tabla payees (antes de transactions por FK)
    await db.execute('''
      CREATE TABLE payees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Crear tabla transactions
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        account_id INTEGER NOT NULL,
        category_id INTEGER,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        transaction_date TEXT NOT NULL,
        from_account_id INTEGER,
        to_account_id INTEGER,
        notes TEXT,
        tags TEXT,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        payee_id INTEGER,
        is_pending INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
        FOREIGN KEY (from_account_id) REFERENCES accounts(id) ON DELETE SET NULL,
        FOREIGN KEY (to_account_id) REFERENCES accounts(id) ON DELETE SET NULL,
        FOREIGN KEY (payee_id) REFERENCES payees(id) ON DELETE SET NULL
      )
    ''');

    // Crear tabla budgets
    await db.execute('''
      CREATE TABLE budgets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        rollover_amount REAL NOT NULL DEFAULT 0.0,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
        UNIQUE(user_id, category_id, month, year)
      )
    ''');

    // Crear tabla exchange_rates
    await db.execute('''
      CREATE TABLE exchange_rates(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        from_currency TEXT NOT NULL,
        to_currency TEXT NOT NULL,
        rate REAL NOT NULL,
        date TEXT NOT NULL,
        is_manual INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        UNIQUE(from_currency, to_currency, date)
      )
    ''');
  }

  /// Actualizar schema cuando cambia la versión
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Sistema de migrations incrementales
    if (oldVersion < 7) {
      // Recrear tabla budgets para asegurar que tenga las columnas correctas (year, month)
      // Dado que es una feature nueva, podemos recrearla sin migrar datos complejos por ahora
      await db.execute('DROP TABLE IF EXISTS budgets');
      await db.execute('''
        CREATE TABLE budgets(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          category_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          rollover_amount REAL NOT NULL DEFAULT 0.0,
          month INTEGER NOT NULL,
          year INTEGER NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
          FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
          UNIQUE(user_id, category_id, month, year)
        )
      ''');
    }

    if (oldVersion < 8) {
      // Create exchange_rates table
      await db.execute('''
        CREATE TABLE exchange_rates(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          from_currency TEXT NOT NULL,
          to_currency TEXT NOT NULL,
          rate REAL NOT NULL,
          date TEXT NOT NULL,
          created_at TEXT NOT NULL,
          UNIQUE(from_currency, to_currency, date)
        )
      ''');
    }

    if (oldVersion < 9) {
      // Add is_manual column to exchange_rates (default 0)
      // Since SQLite doesn't support adding column with constraint easily in one go if table has data,
      // but here we just add a column.
      try {
        await db.execute(
            'ALTER TABLE exchange_rates ADD COLUMN is_manual INTEGER NOT NULL DEFAULT 0');
      } catch (e) {
        // Ignore if already exists (dev safety)
      }
    }

    if (oldVersion < 10) {
      // Create payees table
      await db.execute('''
        CREATE TABLE payees(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          type TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      // Add payee_id to transactions
      try {
        await db
            .execute('ALTER TABLE transactions ADD COLUMN payee_id INTEGER');
        // Note: SQLite doesn't support adding FK constraint via ALTER TABLE easily.
        // We rely on application logic or migration via copy-table if strictness needed.
        // For MVP/Personal Finance, adding column is sufficient.
      } catch (e) {
        // Ignore
      }
    }

    if (oldVersion < 11) {
      // Add is_pending to transactions
      try {
        await db.execute(
            'ALTER TABLE transactions ADD COLUMN is_pending INTEGER NOT NULL DEFAULT 0');
      } catch (e) {
        // Ignore if already exists
      }
    }

    if (oldVersion < 12) {
      // Add display_order to categories
      try {
        await db.execute(
            'ALTER TABLE categories ADD COLUMN display_order INTEGER NOT NULL DEFAULT 0');
      } catch (e) {
        // Ignore if already exists
      }
    }

    if (oldVersion < 13) {
      // Add is_budget_alerts_enabled to users
      try {
        await db.execute(
            'ALTER TABLE users ADD COLUMN is_budget_alerts_enabled INTEGER NOT NULL DEFAULT 1');
      } catch (e) {
        // Ignore
      }
    }

    if (oldVersion < 14) {
      // Add rollover_amount to budgets
      try {
        await db.execute(
            'ALTER TABLE budgets ADD COLUMN rollover_amount REAL NOT NULL DEFAULT 0.0');
      } catch (e) {
        // Ignore
      }
    }
  }

  /// Borrar todos los datos (Factory Reset)
  Future<void> deleteAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      // Orden importante por Foreign Keys
      await txn.delete('transactions');
      await txn.delete('budgets');
      await txn.delete('accounts');
      await txn.delete('categories');
      // No borramos 'users' para mantener la sesión/configuración básica si se desea
      // O si es factory reset total, también users.
      // En este caso, el requerimiento es borrar transacciones, cuentas, configs...
      await txn.delete('users');
    });
  }

  /// Cerrar la base de datos
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
