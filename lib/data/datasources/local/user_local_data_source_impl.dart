import 'package:drift/drift.dart';
import 'package:life_os_finance/data/datasources/local/database.dart';
import 'package:life_os_finance/data/datasources/local/i_user_local_data_source.dart';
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
      await db.delete(db.liabilities).go();
      await db.delete(db.assets).go();
      await db.delete(db.accounts).go();
      await db.delete(db.userProfiles).go();
    });
  }
}
