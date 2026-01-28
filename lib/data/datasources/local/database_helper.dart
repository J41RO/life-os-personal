import 'dart:async'; // StreamController
import 'dart:io'; // File
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'; // Add Web FFI support
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart'; // kIsWeb, debugPrint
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

  // Stream for migration status updates
  final _migrationStatusController = StreamController<String>.broadcast();
  Stream<String> get migrationStatus => _migrationStatusController.stream;

  /// Inicializar la base de datos
  Future<Database> _initDatabase() async {
    try {
      // Inicializar FFI solo si NO es Web (Windows/Linux/MacOS)
      if (kIsWeb) {
        databaseFactory = databaseFactoryFfiWeb;
      } else {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }

      String dbPath;
      // Usar ruta de prueba si está definida
      if (_testPath != null) {
        dbPath = _testPath!;
      } else {
        // Obtener ruta para almacenar la DB
        if (kIsWeb) {
          dbPath = AppConstants.dbName; // En Web usamos path relativo simple
        } else {
          final appDir = await getApplicationSupportDirectory();
          dbPath = join(
            appDir.path,
            AppConstants.dbFolder,
            AppConstants.dbName,
          );
        }
      }

      // Auto-Backup Pre-Open (Safety Check)
      // Only on Desktop/Mobile (requieres File access)
      if (!kIsWeb && _testPath == null) {
        final dbFile = File(dbPath);
        if (await dbFile.exists()) {
          try {
            final backupDir =
                Directory(join(dirname(dbPath), 'backups', 'pre_migration'));
            if (!await backupDir.exists()) {
              await backupDir.create(recursive: true);
            }
            // Keep only last 2 backups
            /* Simple rotation logic could be added here, currently just overwriting 'last'
                   or creating timestamped ones. Let's create timestamped for safety but user 
                   should be aware of space. For this MVP, let's keep 'safety_backup.db' 
                   that is overwritten on every launch, ensuring we have the state BG (Before Go).
                */
            final backupPath = join(backupDir.path, 'safety_backup.db');
            await dbFile.copy(backupPath);
            debugPrint('Safety backup created at $backupPath');
          } catch (e) {
            debugPrint('Failed to create safety backup: $e');
            // Non-blocking, proceed with app launch
          }
        }
      }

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
        email TEXT,
        birth_date TEXT NOT NULL,
        country TEXT NOT NULL,
        currency TEXT NOT NULL,
        google_id TEXT UNIQUE,
        profile_picture_url TEXT,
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
        icon TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Crear tabla debts
    await db.execute('''
      CREATE TABLE debts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        current_balance REAL NOT NULL,
        interest_rate REAL,
        due_date TEXT NOT NULL,
        contact_name TEXT NOT NULL,
        description TEXT,
        is_paid INTEGER NOT NULL DEFAULT 0,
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

    // Crear tabla recurrings (NEW)
    await db.execute('''
      CREATE TABLE recurring_transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        account_id INTEGER NOT NULL,
        category_id INTEGER,
        payee_id INTEGER,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        frequency TEXT NOT NULL,
        start_date TEXT NOT NULL,
        next_run_date TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        last_run_date TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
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

    // Crear tabla de logs de migración (System Table)
    await db.execute('''
      CREATE TABLE _migration_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        from_version INTEGER NOT NULL,
        to_version INTEGER NOT NULL,
        status TEXT NOT NULL, -- 'SUCCESS', 'FIALED'
        error_message TEXT,
        executed_at TEXT NOT NULL
      )
    ''');

    // Log initial creation
    await db.insert('_migration_logs', {
      'from_version': 0,
      'to_version': version,
      'status': 'SUCCESS',
      'executed_at': DateTime.now().toIso8601String(),
    });
  }

  /// Actualizar schema cuando cambia la versión
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Notify start
    _migrationStatusController
        .add('Iniciando actualización... v$oldVersion -> v$newVersion');
    debugPrint('Database Upgrade: v$oldVersion -> v$newVersion');

    try {
      // Sistema de migrations incrementales
      if (oldVersion < 7) {
        _migrationStatusController.add('Optimizando tabla de presupuestos...');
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
        _migrationStatusController
            .add('Añadiendo soporte de tasas de cambio...');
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
        try {
          await db.execute(
              'ALTER TABLE exchange_rates ADD COLUMN is_manual INTEGER NOT NULL DEFAULT 0');
        } catch (e) {
          // Ignore if already exists (dev safety)
        }
      }

      if (oldVersion < 10) {
        _migrationStatusController.add('Configurando beneficiarios...');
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

      if (oldVersion < 15) {
        // Add icon to payees
        try {
          await db.execute('ALTER TABLE payees ADD COLUMN icon TEXT');
        } catch (e) {
          // Ignore
        }
      }

      if (oldVersion < 16) {
        _migrationStatusController.add('Migrando módulo de deudas...');
        // Add debts table
        try {
          await db.execute('''
              CREATE TABLE debts(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER NOT NULL,
                type TEXT NOT NULL,
                amount REAL NOT NULL,
                current_balance REAL NOT NULL,
                interest_rate REAL,
                due_date TEXT NOT NULL,
                contact_name TEXT NOT NULL,
                description TEXT,
                is_paid INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
              )
            ''');
        } catch (e) {
          // Ignore
        }
      }

      if (oldVersion < 17) {
        _migrationStatusController.add('Activar transacciones recurrentes...');
        // Add recurring_transactions table
        try {
          await db.execute('''
              CREATE TABLE recurring_transactions(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER NOT NULL,
                account_id INTEGER NOT NULL,
                category_id INTEGER,
                payee_id INTEGER,
                type TEXT NOT NULL,
                amount REAL NOT NULL,
                description TEXT,
                frequency TEXT NOT NULL,
                start_date TEXT NOT NULL,
                next_run_date TEXT NOT NULL,
                is_active INTEGER NOT NULL DEFAULT 1,
                last_run_date TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
                FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE,
                FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
                FOREIGN KEY (payee_id) REFERENCES payees(id) ON DELETE SET NULL
              )
            ''');
        } catch (e) {
          // Ignore
        }
      }

      if (oldVersion < 18) {
        _migrationStatusController
            .add('Agregando soporte para Google Sign-In...');
        // Add Google authentication fields to users table
        try {
          await db.execute('ALTER TABLE users ADD COLUMN email TEXT');
        } catch (e) {
          // Ignore if already exists
        }
        try {
          await db
              .execute('ALTER TABLE users ADD COLUMN google_id TEXT UNIQUE');
        } catch (e) {
          // Ignore if already exists
        }
        try {
          await db
              .execute('ALTER TABLE users ADD COLUMN profile_picture_url TEXT');
        } catch (e) {
          // Ignore if already exists
        }
      }

      if (oldVersion < 19) {
        _migrationStatusController.add('Reparando schema de usuarios...');
        // Emergency Fix: Re-attempt adding Google auth columns if they are missing
        try {
          await db.execute('ALTER TABLE users ADD COLUMN email TEXT');
        } catch (e) {
          // Ignore
        }
        try {
          await db
              .execute('ALTER TABLE users ADD COLUMN google_id TEXT UNIQUE');
        } catch (e) {
          // Ignore
        }
        try {
          await db
              .execute('ALTER TABLE users ADD COLUMN profile_picture_url TEXT');
        } catch (e) {
          // Ignore
        }
      }

      if (oldVersion < 21) {
        _migrationStatusController.add('Reparando estructura de base de datos (v21)...');
        
        // Helper para verificar columnas
        bool columnExists(List<Map<String, dynamic>> columns, String columnName) {
          return columns.any((c) => c['name'] == columnName);
        }

        final columns = await db.rawQuery('PRAGMA table_info(users)');
        
        if (!columnExists(columns, 'email')) {
          try {
            await db.execute('ALTER TABLE users ADD COLUMN email TEXT');
          } catch (e) { debugPrint('Error adding email: $e'); }
        }

        if (!columnExists(columns, 'google_id')) {
          try {
            await db.execute('ALTER TABLE users ADD COLUMN google_id TEXT');
            await db.execute('CREATE UNIQUE INDEX IF NOT EXISTS idx_users_google_id ON users(google_id)');
          } catch (e) { debugPrint('Error adding google_id: $e'); }
        }

        if (!columnExists(columns, 'profile_picture_url')) {
          try {
            await db.execute('ALTER TABLE users ADD COLUMN profile_picture_url TEXT');
          } catch (e) { debugPrint('Error adding profile_picture_url: $e'); }
        }
      }

      // Log SUCCESS
      await db.insert('_migration_logs', {
        'from_version': oldVersion,
        'to_version': newVersion,
        'status': 'SUCCESS',
        'executed_at': DateTime.now().toIso8601String(),
      });

      _migrationStatusController.add(''); // Clear status
    } catch (e) {
      // Log FAILURE
      await db.insert('_migration_logs', {
        'from_version': oldVersion,
        'to_version': newVersion,
        'status': 'FAILED',
        'error_message': e.toString(),
        'executed_at': DateTime.now().toIso8601String(),
      });
      _migrationStatusController.add('Error en migración: $e');
      rethrow;
    }
  }

  /// Insert a new user into the database
  /// Returns the user ID of the inserted user
  Future<int> insertUser(Map<String, dynamic> userData) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    // Ensure required fields with defaults
    final userMap = {
      'full_name': userData['full_name'] ?? '',
      'email': userData['email'],
      'birth_date': userData['birth_date'] ?? now,
      'country': userData['country'] ?? 'Unknown',
      'currency': userData['base_currency'] ?? 'USD',
      'google_id': userData['google_id'],
      'profile_picture_url': userData['profile_picture_url'],
      'is_budget_alerts_enabled': userData['is_budget_alerts_enabled'] ?? 1,
      'created_at': now,
      'updated_at': now,
    };

    return await db.insert('users', userMap);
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
