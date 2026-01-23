import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/account_repository.dart';
import '../account/update_account_balance_usecase.dart';
import '../../../core/errors/failures.dart';

/// UseCase for creating expense transactions
class CreateExpenseUseCase {
  /// Repository for transaction operations
  final TransactionRepository transactionRepository;

  /// Repository for account operations (for validation)
  final AccountRepository accountRepository;

  /// UseCase for updating balance
  final UpdateAccountBalanceUseCase updateAccountBalance;

  /// Constructor
  CreateExpenseUseCase({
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
    bool isPending = false,
    int? payeeId,
  }) async {
    // Validaciones
    if (amount <= 0) {
      return const Left(ValidationFailure('Amount must be greater than 0'));
    }

    if (transactionDate.isAfter(DateTime.now())) {
      return const Left(
          ValidationFailure('Transaction date cannot be in the future'));
    }

    // Verificar que la cuenta existe
    final accountResult = await accountRepository.getAccount(accountId);

    return await accountResult.fold(
      (failure) => Left(failure),
      (account) async {
        // Crear transacción
        final now = DateTime.now();
        final transaction = TransactionEntity(
          userId: userId,
          accountId: accountId,
          categoryId: categoryId,
          payeeId: payeeId,
          type: 'expense',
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

        // Actualizar balance si la transacción fue creada
        return await createResult.fold(
          (failure) => Left(failure),
          (createdTransaction) async {
            final newBalance = account.balance - amount;

            // Usar el UseCase específico para actualizar el balance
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
