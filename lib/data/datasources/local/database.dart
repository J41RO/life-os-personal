import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:life_os_finance/data/datasources/local/converters/encrypted_string_converter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'database.g.dart';

@DataClassName('UserProfileData')
class UserProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get googleId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get email => text().nullable()();
  DateTimeColumn get birthDate => dateTime().nullable()();
  TextColumn get currency => text()();
  IntColumn get privacyLevel => integer()(); // 0: public, 1: private
  BoolColumn get isFounder => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AccountData')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get name => text()();
  TextColumn get type => text()(); // bank, wallet, crypto
  TextColumn get currency => text()();
  RealColumn get balance => real()();
  // Nuevo: Flag para identificar si es cuenta de gasto diario (disponible)
  BoolColumn get isSpendingAccount =>
      boolean().withDefault(const Constant(true))();

  // Metadatas visuales (icon, color) se guardarán como strings
  TextColumn get iconCode => text().nullable()(); // codePoint del icono
  TextColumn get colorHex => text().nullable()(); // hex string
  // Nuevos detalles
  TextColumn get bankName => text().nullable()();
  TextColumn get accountNumber =>
      text().map(const EncryptedStringConverter()).nullable()();
  TextColumn get seedPhrase =>
      text().map(const EncryptedStringConverter()).nullable()();
  TextColumn get publicAddress => text().nullable()();
  RealColumn get creditLimit => real().nullable()();
  TextColumn get subtype =>
      text().nullable()(); // savings, checking, debit, credit

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AssetData')
class Assets extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get name => text()();
  // Tipos: RealEstate, Vehicle, Investment, Jewelry, Other
  TextColumn get type => text()();
  TextColumn get currency => text()();
  RealColumn get estimatedValue => real()();
  TextColumn get location => text().nullable()(); // Dirección o ubicación
  TextColumn get notes => text().nullable()();
  DateTimeColumn get acquisitionDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LiabilityData')
class Liabilities extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get name => text()();
  // Tipos: Mortgage, CreditCard, PersonalLoan, VehicleLoan, Other
  TextColumn get type => text()();
  TextColumn get currency => text()();
  RealColumn get totalAmount => real()(); // Monto total de la deuda
  RealColumn get remainingAmount => real()(); // Lo que falta por pagar
  RealColumn get interestRate => real().nullable()(); // Tasa de interés anual %
  DateTimeColumn get dueDate => dateTime().nullable()(); // Fecha límite de pago

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryData')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get name => text()();
  TextColumn get iconCode => text().nullable()();
  TextColumn get colorHex => text().nullable()();
  TextColumn get parentId => text().nullable().references(Categories, #id)();
  TextColumn get type => text()(); // income, expense

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionData')
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get accountId => text().references(Accounts, #id)();
  RealColumn get amount => real()();
  // Tipos: income, expense, transfer
  TextColumn get type => text()();
  TextColumn get category => text().nullable()(); // Deprecado, usar categoryId
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();

  // Para transferencias
  TextColumn get toAccountId => text().nullable().references(Accounts, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BudgetData')
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get categoryId => text().references(Categories, #id)();
  RealColumn get amountLimit => real()();
  TextColumn get period => text()(); // monthly, weekly

  @override
  Set<Column> get primaryKey => {id};
}

/// Historial de períodos de presupuesto
/// Guarda el límite y gasto real de cada mes/semana
@DataClassName('BudgetPeriodHistoryData')
class BudgetPeriodHistories extends Table {
  TextColumn get id => text()();
  TextColumn get budgetId => text().references(Budgets, #id)();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get userId => text().references(UserProfiles, #id)();
  DateTimeColumn get periodStart => dateTime()();
  DateTimeColumn get periodEnd => dateTime()();
  RealColumn get plannedLimit => real()();
  RealColumn get actualSpent => real().withDefault(const Constant(0.0))();
  TextColumn get periodType => text()(); // monthly, weekly
  BoolColumn get isClosed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('NotificationData')
class Notifications extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfiles, #id)();
  TextColumn get type => text()(); // budgetWarning, budgetExceeded, etc.
  TextColumn get priority => text()(); // low, medium, high, critical
  TextColumn get title => text()();
  TextColumn get message => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get readAt => dateTime().nullable()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  TextColumn get actionRoute => text().nullable()(); // Ruta para navegar
  TextColumn get relatedEntityId => text().nullable()(); // ID relacionado
  TextColumn get metadata => text().nullable()(); // JSON string para datos extra

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    UserProfiles,
    Accounts,
    Assets,
    Liabilities,
    Transactions,
    Categories,
    Budgets,
    BudgetPeriodHistories,
    Notifications,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // Constructor para pruebas (In-Memory)
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // En la versión 2 agregamos las tablas financieras
          await m.createTable(accounts);
          await m.createTable(assets);
          await m.createTable(liabilities);
          await m.createTable(transactions);
        }
        if (from < 3) {
          // Agregamos detalles específicos a las cuentas
          await m.addColumn(accounts, accounts.bankName);
          await m.addColumn(accounts, accounts.accountNumber);
          await m.addColumn(accounts, accounts.seedPhrase);
          await m.addColumn(accounts, accounts.publicAddress);
        }
        if (from < 4) {
          // Agregamos cupo de crédito (Credit Limit)
          await m.addColumn(accounts, accounts.creditLimit);
        }
        if (from < 5) {
          // Agregamos subtipo de cuenta (Savings, Checking, Debit, Credit)
          await m.addColumn(accounts, accounts.subtype);
        }
        if (from < 6) {
          // Agregamos tabla de categorías y vinculamos transacciones
          await m.createTable(categories);
          await m.addColumn(transactions, transactions.categoryId);
          // Permitimos que 'category' sea nullable para la transición
          await m.alterTable(TableMigration(transactions));
        }
        if (from < 7) {
          // Agregamos la tabla de presupuestos
          await m.createTable(budgets);
        }
        if (from < 8) {
          // Agregamos la tabla de notificaciones
          await m.createTable(notifications);
        }
        if (from < 9) {
          // Agregamos la tabla de historial de períodos de presupuesto
          await m.createTable(budgetPeriodHistories);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'life_os_finance.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
