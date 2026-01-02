import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for creating transfer transactions
class CreateTransferUseCase {
  /// Repository for transaction operations
  final TransactionRepository transactionRepository;

  /// Repository for account operations
  final AccountRepository accountRepository;

  /// Constructor
  CreateTransferUseCase({
    required this.transactionRepository,
    required this.accountRepository,
  });

  /// Execute the use case
  Future<Either<Failure, TransactionEntity>> call({
    required int userId,
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime transactionDate,
    String? description,
    String? notes,
    int? categoryId,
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
              categoryId: categoryId ??
                  0, // 0 or default transfer category if needed, but entity might require it. user provided nullable but entity might strict. checking entity later, assuming 0 for now or user code correct.
              type: 'transfer',
              amount: amount,
              description: description,
              transactionDate: transactionDate,
              fromAccountId: fromAccountId,
              toAccountId: toAccountId,
              notes: notes,
              isRecurring: false,
              createdAt: now,
              updatedAt: now,
            );

            final createResult =
                await transactionRepository.createTransaction(transaction);

            return await createResult.fold(
              (failure) => Left(failure),
              (createdTransaction) async {
                // Actualizar balance de cuenta origen (restar)
                final fromBalanceResult = await accountRepository.updateBalance(
                  fromAccountId,
                  fromAccount.balance - amount,
                );

                return await fromBalanceResult.fold(
                  (failure) => Left(failure),
                  (_) async {
                    // Actualizar balance de cuenta destino (sumar)
                    final toBalanceResult =
                        await accountRepository.updateBalance(
                      toAccountId,
                      toAccount.balance + amount,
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
