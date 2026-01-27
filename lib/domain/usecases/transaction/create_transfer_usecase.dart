import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/account_repository.dart';
import '../account/update_account_balance_usecase.dart';
import '../../../core/errors/failures.dart';

/// UseCase for creating transfer transactions
class CreateTransferUseCase {
  /// Repository for transaction operations
  final TransactionRepository transactionRepository;

  /// Repository for account operations
  final AccountRepository accountRepository;

  /// UseCase for updating balance
  final UpdateAccountBalanceUseCase updateAccountBalance;

  /// Constructor
  CreateTransferUseCase({
    required this.transactionRepository,
    required this.accountRepository,
    required this.updateAccountBalance,
  });

  /// Execute the use case
  Future<Either<Failure, TransactionEntity>> call({
    required int userId,
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    double? destinationAmount,
    required DateTime transactionDate,
    String? description,
    String? notes,
    int? categoryId,
    int? payeeId,
    bool isPending = false,
  }) async {
    if (amount <= 0) {
      return const Left(ValidationFailure('Amount must be greater than 0'));
    }

    if (fromAccountId == toAccountId) {
      return const Left(
          ValidationFailure('Cannot transfer to the same account'));
    }

    if (transactionDate.isAfter(DateTime.now())) {
      return const Left(
          ValidationFailure('Transaction date cannot be in the future'));
    }

    // Obtener ambas cuentas
    final fromAccountResult = await accountRepository.getAccount(fromAccountId);

    return await fromAccountResult.fold(
      (failure) => Left(failure),
      (fromAccount) async {
        final toAccountResult = await accountRepository.getAccount(toAccountId);

        return await toAccountResult.fold(
          (failure) => Left(failure),
          (toAccount) async {
            final now = DateTime.now();
            final transaction = TransactionEntity(
              userId: userId,
              accountId: fromAccountId,
              categoryId: categoryId ?? 0,
              payeeId: payeeId,
              type: 'transfer',
              amount: amount,
              description: description,
              transactionDate: transactionDate,
              fromAccountId: fromAccountId,
              toAccountId: toAccountId,
              notes: notes,
              isRecurring: false,
              isPending: isPending,
              createdAt: now,
              updatedAt: now,
            );

            final createResult =
                await transactionRepository.createTransaction(transaction);

            return await createResult.fold(
              (failure) => Left(failure),
              (createdTransaction) async {
                // Actualizar balance de cuenta origen (restar)
                final originBalance = fromAccount.balance - amount;
                final fromBalanceResult = await updateAccountBalance(
                  accountId: fromAccountId,
                  newBalance: originBalance,
                );

                return await fromBalanceResult.fold(
                  (failure) => Left(failure),
                  (_) async {
                    // Actualizar balance de cuenta destino (sumar)
                    // Si hay destinationAmount (multivisa), usarlo. Si no, usar amount original (1:1).
                    final creditAmount = destinationAmount ?? amount;
                    final destBalance = toAccount.balance + creditAmount;

                    final toBalanceResult = await updateAccountBalance(
                      accountId: toAccountId,
                      newBalance: destBalance,
                    );

                    return toBalanceResult.fold(
                      (failure) => Left(failure),
                      (_) => Right(createdTransaction),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
