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

  /// Ruta de base de datos para pruebas
  static String? _testPath;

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
        version: AppConstants.dbVersion,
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
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL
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
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
        FOREIGN KEY (from_account_id) REFERENCES accounts(id) ON DELETE SET NULL,
        FOREIGN KEY (to_account_id) REFERENCES accounts(id) ON DELETE SET NULL
      )
    ''');

    // Crear tabla budgets
    await db.execute('''
      CREATE TABLE budgets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        amount REAL NOT NULL,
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
  }

  /// Cerrar la base de datos
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
