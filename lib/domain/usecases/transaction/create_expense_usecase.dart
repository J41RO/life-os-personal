import 'package:dartz/dartz.dart';
import '../../entities/transaction_entity.dart';
import '../../repositories/transaction_repository.dart';
import '../../repositories/account_repository.dart';
import '../../../core/errors/failures.dart';

/// UseCase for creating expense transactions
class CreateExpenseUseCase {
  /// Repository for transaction operations
  final TransactionRepository transactionRepository;

  /// Repository for account operations
  final AccountRepository accountRepository;

  /// Constructor
  CreateExpenseUseCase({
    required this.transactionRepository,
    required this.accountRepository,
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
        // Verificar saldo suficiente (opcional, permite negativos)
        // if (account.balance < amount) {
        //   return Left(ValidationFailure('Insufficient balance'));
        // }

        // Crear transacción
        final now = DateTime.now();
        final transaction = TransactionEntity(
          userId: userId,
          accountId: accountId,
          categoryId: categoryId,
          type: 'expense',
          amount: amount,
          description: description,
          transactionDate: transactionDate,
          notes: notes,
          tags: tags,
          isRecurring: isRecurring,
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
            final balanceResult = await accountRepository.updateBalance(
              accountId,
              newBalance,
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
