import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart'; // Added missing import
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/transaction/create_transfer_usecase.dart';

import 'package:personal_finance/domain/usecases/account/update_account_balance_usecase.dart';

import 'create_transfer_usecase_test.mocks.dart';

@GenerateMocks(
    [TransactionRepository, AccountRepository, UpdateAccountBalanceUseCase])
void main() {
  late CreateTransferUseCase useCase;
  late MockTransactionRepository mockTransactionRepo;
  late MockAccountRepository mockAccountRepo;
  late MockUpdateAccountBalanceUseCase mockUpdateAccountBalance;

  setUp(() {
    mockTransactionRepo = MockTransactionRepository();
    mockAccountRepo = MockAccountRepository();
    mockUpdateAccountBalance = MockUpdateAccountBalanceUseCase();
    useCase = CreateTransferUseCase(
      transactionRepository: mockTransactionRepo,
      accountRepository: mockAccountRepo,
      updateAccountBalance: mockUpdateAccountBalance,
    );
  });

  group('CreateTransferUseCase', () {
    const userId = 1;
    const fromId = 1;
    const toId = 2;
    const amount = 100.0;

    final fromAccount = AccountEntity(
        id: fromId,
        userId: userId,
        name: 'From',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000,
        currency: 'COP',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now());

    final toAccount = AccountEntity(
        id: toId,
        userId: userId,
        name: 'To',
        type: 'bank',
        balance: 500.0,
        initialBalance: 500,
        currency: 'COP',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now());

    test('should transfer and update both balances', () async {
      when(mockAccountRepo.getAccount(fromId))
          .thenAnswer((_) async => Right(fromAccount));
      when(mockAccountRepo.getAccount(toId))
          .thenAnswer((_) async => Right(toAccount));

      when(mockTransactionRepo.createTransaction(any)).thenAnswer((_) async =>
          Right(TransactionEntity(
              id: 1,
              userId: userId,
              accountId: fromId,
              categoryId: 0,
              type: 'transfer',
              amount: amount,
              transactionDate: DateTime.now(),
              isRecurring: false,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now())));

      when(mockUpdateAccountBalance.call(accountId: fromId, newBalance: 900.0))
          .thenAnswer((_) async => Right(fromAccount.copyWith(balance: 900)));
      when(mockUpdateAccountBalance.call(accountId: toId, newBalance: 600.0))
          .thenAnswer((_) async => Right(toAccount.copyWith(balance: 600)));

      final result = await useCase(
        userId: userId,
        fromAccountId: fromId,
        toAccountId: toId,
        amount: amount,
        transactionDate: DateTime.now().subtract(const Duration(minutes: 1)),
      );

      expect(result.isRight(), true);
      verify(
          mockUpdateAccountBalance.call(accountId: fromId, newBalance: 900.0));
      verify(mockUpdateAccountBalance.call(accountId: toId, newBalance: 600.0));
    });

    test('should fail when same account', () async {
      final result = await useCase(
        userId: userId,
        fromAccountId: fromId,
        toAccountId: fromId,
        amount: amount,
        transactionDate: DateTime.now(),
      );
      expect(result.isLeft(), true);
    });

    test('should fail when amount <= 0', () async {
      final result = await useCase(
        userId: userId,
        fromAccountId: fromId,
        toAccountId: toId,
        amount: 0,
        transactionDate: DateTime.now(),
      );
      expect(result.isLeft(), true);
    });

    test('should fail when from account not found', () async {
      when(mockAccountRepo.getAccount(fromId))
          .thenAnswer((_) async => const Left(DatabaseFailure('Not found')));

      final result = await useCase(
        userId: userId,
        fromAccountId: fromId,
        toAccountId: toId,
        amount: amount,
        transactionDate: DateTime.now(),
      );
      expect(result.isLeft(), true);
    });

    test('should fail when to account not found', () async {
      when(mockAccountRepo.getAccount(fromId))
          .thenAnswer((_) async => Right(fromAccount));
      when(mockAccountRepo.getAccount(toId))
          .thenAnswer((_) async => const Left(DatabaseFailure('Not found')));

      final result = await useCase(
        userId: userId,
        fromAccountId: fromId,
        toAccountId: toId,
        amount: amount,
        transactionDate: DateTime.now(),
      );
      expect(result.isLeft(), true);
    });
  });
}
