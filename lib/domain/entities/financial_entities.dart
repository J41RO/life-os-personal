enum AssetType { realEstate, vehicle, investment, jewelry, other }

enum LiabilityType { mortgage, creditCard, personalLoan, vehicleLoan, other }

enum AccountType { bank, wallet, crypto, investment, cash, creditCard }

class Account {
  final String id;
  final String name;
  final AccountType type;
  final String currency;
  final double balance;
  final bool
  isSpendingAccount; // True: Suma a Saldo Disponible. False: Solo Patrimonio.
  final String? iconCode;
  final String? colorHex;
  final String? subtype; // savings, checking, debit, credit
  // Detalles específicos
  final String? bankName;
  final String? accountNumber;
  final String? seedPhrase; // Ojo: sensible
  final String? publicAddress;
  final double? creditLimit;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.balance,
    this.isSpendingAccount = true,
    this.iconCode,
    this.colorHex,
    this.bankName,
    this.accountNumber,
    this.seedPhrase,
    this.publicAddress,
    this.creditLimit,
    this.subtype,
  });
}

class Asset {
  final String id;
  final String name;
  final AssetType type;
  final String currency;
  final double estimatedValue;
  final String? location;
  final String? notes;

  Asset({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.estimatedValue,
    this.location,
    this.notes,
  });
}

class Liability {
  final String id;
  final String name;
  final LiabilityType type;
  final String currency;
  final double totalAmount;
  final double remainingAmount;
  final double? interestRate;
  final DateTime? dueDate;

  Liability({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.totalAmount,
    required this.remainingAmount,
    this.interestRate,
    this.dueDate,
  });
}

class FinancialSummary {
  final double availableBalance; // Solo cuentas spending
  final double totalAssets; // Todas las cuentas + Assets
  final double totalLiabilities; // Suma de Liabilities
  final double netWorth; // Assets - Liabilities
  final List<Account> accounts;

  FinancialSummary({
    required this.availableBalance,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.netWorth,
    required this.accounts,
  });
}
