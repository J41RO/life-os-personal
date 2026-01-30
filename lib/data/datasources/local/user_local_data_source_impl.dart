import 'package:drift/drift.dart';
import 'package:life_os_finance/data/datasources/local/database.dart';
import 'package:life_os_finance/data/datasources/local/i_user_local_data_source.dart';
import 'package:life_os_finance/data/datasources/local/seeder/default_categories_seeder.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';

class UserLocalDataSourceImpl implements IUserLocalDataSource {
  final AppDatabase db;

  UserLocalDataSourceImpl(this.db);

  @override
  Future<void> cacheUser(UserProfile user) async {
    await db
        .into(db.userProfiles)
        .insertOnConflictUpdate(
          UserProfilesCompanion(
            id: Value(user.id),
            googleId: Value(user.googleId),
            name: Value(user.name),
            email: Value(user.email),
            birthDate: Value(user.birthDate),
            currency: Value(user.currency),
            privacyLevel: Value(user.privacyLevel.index),
            isFounder: Value(user.isFounder),
          ),
        );
  }

  @override
  Future<UserProfile> getUser() async {
    final UserProfileData result = await db.select(db.userProfiles).getSingle();
    return UserProfile(
      id: result.id,
      googleId: result.googleId,
      name: result.name,
      email: result.email,
      birthDate: result.birthDate,
      currency: result.currency,
      privacyLevel: PrivacyLevel.values[result.privacyLevel],
      isFounder: result.isFounder,
    );
  }

  @override
  Future<FinancialSummary?> getFinancialSummary() async {
    // 1. Sumar Saldo Disponible (Todas las cuentas marcadas como 'isSpendingAccount')
    final spendingAccountsQuery = db.select(db.accounts)
      ..where((tbl) => tbl.isSpendingAccount.equals(true));
    final spendingAccounts = await spendingAccountsQuery.get();
    final availableBalance = spendingAccounts.fold(
      0.0,
      (sum, acc) => sum + acc.balance,
    );

    // 2. Sumar Total de Cuentas (Todas las cuentas, para NetWorth)
    final allAccounts = await db.select(db.accounts).get();
    final totalAccountsBalance = allAccounts.fold(
      0.0,
      (sum, acc) => sum + acc.balance,
    );

    // 3. Sumar Activos (Assets)
    final allAssets = await db.select(db.assets).get();
    final totalAssetsValue = allAssets.fold(
      0.0,
      (sum, asset) => sum + asset.estimatedValue,
    );

    // 4. Sumar Pasivos (Liabilities)
    final allLiabilities = await db.select(db.liabilities).get();
    final totalLiabilitiesValue = allLiabilities.fold(
      0.0,
      (sum, liab) => sum + liab.remainingAmount,
    );

    // Cuentas Total + Activos
    final totalAssets = totalAccountsBalance + totalAssetsValue;

    // Calculo Patrimonio Neto
    // 5. Obtener transacciones recientes (últimas 10)
    final recentTransactionsQuery = db.select(db.transactions)
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      ])
      ..limit(10);
    final recentTransactionsData = await recentTransactionsQuery.get();

    // Calculo Patrimonio Neto
    final netWorth = totalAssets - totalLiabilitiesValue;

    return FinancialSummary(
      availableBalance: availableBalance,
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilitiesValue,
      netWorth: netWorth,
      accounts: allAccounts.map((acc) {
        return Account(
          id: acc.id,
          name: acc.name,
          type: AccountType.values.firstWhere(
            (e) => e.name == acc.type,
            orElse: () => AccountType.bank,
          ),
          currency: acc.currency,
          balance: acc.balance,
          isSpendingAccount: acc.isSpendingAccount,
          iconCode: acc.iconCode,
          colorHex: acc.colorHex,
          bankName: acc.bankName,
          accountNumber: acc.accountNumber,
          seedPhrase: acc.seedPhrase,
          publicAddress: acc.publicAddress,
          creditLimit: acc.creditLimit,
          subtype: acc.subtype,
        );
      }).toList(),
      recentTransactions: recentTransactionsData.map((t) {
        return Transaction(
          id: t.id,
          userId: t.userId,
          accountId: t.accountId,
          amount: t.amount,
          type: TransactionType.values.firstWhere(
            (e) => e.name == t.type,
            orElse: () => TransactionType.expense,
          ),
          categoryId: t.categoryId,
          date: t.date,
          note: t.note,
          toAccountId: t.toAccountId,
        );
      }).toList(),
    );
  }

  @override
  Future<void> saveAsset(Asset asset, String userId) async {
    await db
        .into(db.assets)
        .insert(
          AssetsCompanion(
            id: Value(asset.id),
            userId: Value(userId),
            name: Value(asset.name),
            type: Value(asset.type.name),
            estimatedValue: Value(asset.estimatedValue),
            currency: Value(asset.currency),
          ),
        );
  }

  @override
  Future<void> saveAccount(Account account, String userId) async {
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion(
            id: Value(account.id),
            userId: Value(userId),
            name: Value(account.name),
            type: Value(account.type.name),
            currency: Value(account.currency),
            balance: Value(account.balance),
            isSpendingAccount: Value(account.isSpendingAccount),
            iconCode: Value(account.iconCode),
            colorHex: Value(account.colorHex),
            bankName: Value(account.bankName),
            accountNumber: Value(account.accountNumber),
            seedPhrase: Value(account.seedPhrase),
            publicAddress: Value(account.publicAddress),
            creditLimit: Value(account.creditLimit),
            subtype: Value(account.subtype),
          ),
        );
  }

  @override
  Future<void> deleteAllData() async {
    await db.transaction(() async {
      await db.delete(db.transactions).go();
      await db.delete(db.categories).go();
      await db.delete(db.liabilities).go();
      await db.delete(db.assets).go();
      await db.delete(db.accounts).go();
      await db.delete(db.userProfiles).go();
    });
  }

  @override
  Future<void> seedDefaultCategories(String userId) async {
    final seeder = DefaultCategoriesSeeder(db, userId);
    await seeder.seed();
  }

  @override
  Future<List<Category>> getCategories(String userId, CategoryType type) async {
    final query = db.select(db.categories)
      ..where((t) => t.userId.equals(userId) & t.type.equals(type.name));

    final results = await query.get();

    return _buildHierarchy(results, type);
  }

  List<Category> _buildHierarchy(
    List<CategoryData> dataList,
    CategoryType type,
  ) {
    final Map<String?, List<CategoryData>> groupedByParent = {};
    for (var data in dataList) {
      groupedByParent.putIfAbsent(data.parentId, () => []).add(data);
    }

    List<Category> buildLevel(String? parentId) {
      final children = groupedByParent[parentId] ?? [];
      return children.map((data) {
        return Category(
          id: data.id,
          userId: data.userId,
          name: data.name,
          iconCode: data.iconCode,
          colorHex: data.colorHex,
          parentId: data.parentId,
          type: type,
          subCategories: buildLevel(data.id),
        );
      }).toList();
    }

    return buildLevel(null);
  }

  @override
  Future<void> saveCategory(Category category) async {
    await db
        .into(db.categories)
        .insertOnConflictUpdate(
          CategoriesCompanion.insert(
            id: category.id,
            userId: category.userId,
            name: category.name,
            iconCode: Value(category.iconCode),
            colorHex: Value(category.colorHex),
            parentId: Value(category.parentId),
            type: category.type.name,
          ),
        );
  }

  @override
  Future<void> deleteCategory(String id) async {
    await (db.delete(db.categories)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<void> updateAccountBalance(String accountId, double newBalance) async {
    await (db.update(db.accounts)..where((t) => t.id.equals(accountId))).write(
      AccountsCompanion(balance: Value(newBalance)),
    );
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    await db
        .into(db.transactions)
        .insertOnConflictUpdate(
          TransactionsCompanion.insert(
            id: transaction.id,
            userId: transaction.userId,
            accountId: transaction.accountId,
            amount: transaction.amount,
            type: transaction.type.name,
            categoryId: Value(transaction.categoryId),
            date: transaction.date,
            note: Value(transaction.note),
            toAccountId: Value(transaction.toAccountId),
          ),
        );
  }

  @override
  Future<List<Transaction>> getTransactions({
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    String? accountId,
    String? categoryId,
  }) async {
    var statement = db.select(db.transactions);

    if (userId != null) {
      statement = statement..where((t) => t.userId.equals(userId));
    }
    if (startDate != null) {
      statement = statement
        ..where((t) => t.date.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      statement = statement
        ..where((t) => t.date.isSmallerOrEqualValue(endDate));
    }
    if (accountId != null) {
      statement = statement..where((t) => t.accountId.equals(accountId));
    }
    if (categoryId != null) {
      statement = statement..where((t) => t.categoryId.equals(categoryId));
    }

    final results = await statement.get();

    return results.map((t) {
      return Transaction(
        id: t.id,
        userId: t.userId,
        accountId: t.accountId,
        amount: t.amount,
        type: TransactionType.values.firstWhere(
          (e) => e.name == t.type,
          orElse: () => TransactionType.expense,
        ),
        categoryId: t.categoryId,
        date: t.date,
        note: t.note,
        toAccountId: t.toAccountId,
      );
    }).toList();
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await (db.delete(db.transactions)..where((t) => t.id.equals(id))).go();
  }
}
