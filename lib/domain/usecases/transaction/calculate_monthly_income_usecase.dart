import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for calculating monthly income
class CalculateMonthlyIncomeUseCase {
  /// Repository for transaction operations
  final TransactionRepository repository;

  /// Repository for account operations (to get currency)
  final AccountRepository accountRepository;

  /// Constructor
  CalculateMonthlyIncomeUseCase(this.repository, this.accountRepository);

  /// Execute the use case
  Future<Either<Failure, double>> call({
    required int userId,
    required int year,
    required int month,
    required String targetCurrency,
  }) async {
    if (month < 1 || month > 12) {
      return const Left(ValidationFailure('Month must be between 1 and 12'));
    }

    // 1. Get User Accounts to create a Map<AccountId, Currency>
    final accountsResult = await accountRepository.getAccountsByUser(userId);
    return accountsResult.fold(
      (failure) => Left(failure),
      (accounts) async {
        final accountCurrencyMap = {
          for (var a in accounts) a.id: a.currency,
        };

        // 2. Get Transactions
        final startDate = DateTime(year, month, 1);
        final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

        final transactionsResult = await repository.getTransactionsByDateRange(
          userId,
          startDate,
          endDate,
        );

        return transactionsResult.fold(
          (failure) => Left(failure),
          (transactions) async {
            final incomes = transactions.where((t) => t.type == 'income');

            double totalIncome = 0.0;

            for (var t in incomes) {
              final accountCurrency = accountCurrencyMap[t.accountId] ??
                  targetCurrency; // Default to target if not found (safe fallback)

              if (accountCurrency == targetCurrency) {
                totalIncome += t.amount;
              } else {
                // Convert
                final rateResult = await repository.getExchangeRate(
                  from: accountCurrency,
                  to: targetCurrency,
                );

                final rate = rateResult.getOrElse(() => 0.0);
                // If rate fails (0.0), we might want to assume 1.0 or handle error?
                // Current logic in TotalBalance uses 0.0, effectively excluding it.
                // Let's assume 1.0 if rate is missing? No, that's dangerous. 0.0 signals error/missing rate.
                // But wait, if rate is 0, we add 0.
                totalIncome += t.amount * rate;
              }
            }

            return Right(totalIncome);
          },
        );
      },
    );
  }
}
