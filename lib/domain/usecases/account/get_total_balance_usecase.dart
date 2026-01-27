import 'package:dartz/dartz.dart';
import '../../repositories/account_repository.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase para calcular el balance total de todas las cuentas
class GetTotalBalanceUseCase {
  /// Repositorio de cuentas
  final AccountRepository accountRepository;

  /// Repositorio de transacciones (para tasa de cambio)
  final TransactionRepository transactionRepository;

  /// Repositorio de usuarios (para moneda base)
  final UserRepository userRepository;

  /// Constructor
  GetTotalBalanceUseCase({
    required this.accountRepository,
    required this.transactionRepository,
    required this.userRepository,
  });

  /// Calcula el balance total de todas las cuentas activas
  ///
  /// Parámetros:
  /// - userId: ID del usuario
  /// - includeInactive: Si true, incluye cuentas inactivas en el cálculo
  ///
  /// Returns:
  /// - Right(double): Total balance
  /// - Left(Failure): Error al obtener cuentas
  Future<Either<Failure, double>> call({
    required int userId,
    bool includeInactive = false,
  }) async {
    // 1. Get Accounts
    final accountsResult = includeInactive
        ? await accountRepository.getAccountsByUser(userId)
        : await accountRepository.getActiveAccounts(userId);

    return accountsResult.fold(
      (failure) => Left(failure),
      (accounts) async {
        if (accounts.isEmpty) return const Right(0.0);

        // 2. Get User Currency (Home Currency)
        final userResult = await userRepository.getUser(userId);
        return userResult.fold(
          (failure) => Left(failure),
          (user) async {
            final homeCurrency = user.currency;
            double totalBalance = 0.0;

            // 3. Iterate and Convert
            for (final account in accounts) {
              if (account.currency == homeCurrency) {
                totalBalance += account.balance;
              } else {
                // Convert Foreign -> Home
                final rateResult = await transactionRepository.getExchangeRate(
                  from: account.currency,
                  to: homeCurrency,
                );

                if (rateResult.isLeft()) {
                  // If we cannot convert, we cannot reliably calculate total.
                  // Return failure instead of a wrong naive sum.
                  return rateResult.fold(
                      (f) => Left(f), (_) => const Right(0.0));
                }

                final rate = rateResult.getOrElse(
                    () => 0.0); // Should be unreachable given check above
                totalBalance += (account.balance * rate);
              }
            }
            return Right(totalBalance);
          },
        );
      },
    );
  }
}
