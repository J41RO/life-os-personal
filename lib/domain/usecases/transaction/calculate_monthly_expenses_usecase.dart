import 'package:dartz/dartz.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for calculating monthly expenses
class CalculateMonthlyExpensesUseCase {
  /// Repository for transaction operations
  final TransactionRepository repository;

  /// Repository for account operations (to get currency)
  final AccountRepository accountRepository;

  /// Constructor
  CalculateMonthlyExpensesUseCase(this.repository, this.accountRepository);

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
            final expenses = transactions
                .where((t) => t.type == 'expense'); // Filter expenses

            double totalExpenses = 0.0;

            for (var t in expenses) {
              final accountCurrency =
                  accountCurrencyMap[t.accountId] ?? targetCurrency;

              if (accountCurrency == targetCurrency) {
                totalExpenses += t.amount;
              } else {
                // Convert
                final rateResult = await repository.getExchangeRate(
                  from: accountCurrency,
                  to: targetCurrency,
                );

                final rate = rateResult.getOrElse(() => 0.0);
                totalExpenses += t.amount * rate;
              }
            }

            return Right(totalExpenses);
          },
        );
      },
    );
  }
}
