import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/account_repository.dart';
import '../account/update_account_balance_usecase.dart';
import '../../../core/errors/failures.dart';

/// UseCase for creating income transactions
class CreateIncomeUseCase {
  /// Repository for transaction operations
  final TransactionRepository transactionRepository;

  /// Repository for account operations
  final AccountRepository accountRepository;

  /// UseCase for updating balance
  final UpdateAccountBalanceUseCase updateAccountBalance;

  /// Constructor
  CreateIncomeUseCase({
    required this.transactionRepository,
    required this.accountRepository,
    required this.updateAccountBalance,
  });

  /// Execute the use case
  Future<Either<Failure, TransactionEntity>> call({
    required int userId,
    required int accountId,
    required int categoryId,
    required double amount,
    required DateTime transactionDate,
    String? description,
    String? notes,
    String? tags,
    bool isRecurring = false,
    int? payeeId,
    bool isPending = false,
  }) async {
    if (amount <= 0) {
      return const Left(ValidationFailure('Amount must be greater than 0'));
    }

    if (transactionDate.isAfter(DateTime.now())) {
      return const Left(
          ValidationFailure('Transaction date cannot be in the future'));
    }

    final accountResult = await accountRepository.getAccount(accountId);

    return await accountResult.fold(
      (failure) => Left(failure),
      (account) async {
        final now = DateTime.now();
        final transaction = TransactionEntity(
          userId: userId,
          accountId: accountId,
          categoryId: categoryId,
          payeeId: payeeId,
          type: 'income',
          amount: amount,
          description: description,
          transactionDate: transactionDate,
          notes: notes,
          tags: tags,
          isRecurring: isRecurring,
          isPending: isPending,
          createdAt: now,
          updatedAt: now,
        );

        final createResult =
            await transactionRepository.createTransaction(transaction);

        return await createResult.fold(
          (failure) => Left(failure),
          (createdTransaction) async {
            final newBalance = account.balance + amount;

            // Usar el UseCase específico
            final balanceResult = await updateAccountBalance(
              accountId: accountId,
              newBalance: newBalance,
            );

            return balanceResult.fold(
              (failure) => Left(failure),
              (_) => Right(createdTransaction),
            );
          },
        );
      },
    );
  }
}
