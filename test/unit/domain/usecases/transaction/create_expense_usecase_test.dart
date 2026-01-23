import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/transaction/create_expense_usecase.dart';

import 'package:personal_finance/domain/usecases/account/update_account_balance_usecase.dart';

import 'create_expense_usecase_test.mocks.dart';

@GenerateMocks(
    [TransactionRepository, AccountRepository, UpdateAccountBalanceUseCase])
void main() {
  late CreateExpenseUseCase useCase;
  late MockTransactionRepository mockTransactionRepo;
  late MockAccountRepository mockAccountRepo;
  late MockUpdateAccountBalanceUseCase mockUpdateAccountBalance;

  setUp(() {
    mockTransactionRepo = MockTransactionRepository();
    mockAccountRepo = MockAccountRepository();
    mockUpdateAccountBalance = MockUpdateAccountBalanceUseCase();
    useCase = CreateExpenseUseCase(
      transactionRepository: mockTransactionRepo,
      accountRepository: mockAccountRepo,
      updateAccountBalance: mockUpdateAccountBalance,
    );
  });

  group('CreateExpenseUseCase', () {
    const userId = 1;
    const accountId = 1;
    const categoryId = 1;
    const amount = 100.0;
    final transactionDate = DateTime(2025, 1, 15);

    final testAccount = AccountEntity(
      id: accountId,
      userId: userId,
      name: 'Test Account',
      type: 'bank',
      balance: 1000.0,
      initialBalance: 1000.0,
      currency: 'COP',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should create expense and update balance', () async {
      when(mockAccountRepo.getAccount(accountId))
          .thenAnswer((_) async => Right(testAccount));
      when(mockTransactionRepo.createTransaction(any))
          .thenAnswer((_) async => Right(TransactionEntity(
                id: 1,
                userId: userId,
                accountId: accountId,
                categoryId: categoryId,
                type: 'expense',
                amount: amount,
                transactionDate: transactionDate,
                isRecurring: false,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));
      when(mockUpdateAccountBalance.call(
              accountId: accountId, newBalance: 900.0))
          .thenAnswer((_) async => Right(testAccount.copyWith(balance: 900.0)));

      final result = await useCase(
        userId: userId,
        accountId: accountId,
        categoryId: categoryId,
        amount: amount,
        transactionDate: transactionDate,
      );

      expect(result.isRight(), true);
      verify(mockAccountRepo.getAccount(accountId));
      verify(mockTransactionRepo.createTransaction(any));
      verify(mockUpdateAccountBalance.call(
          accountId: accountId, newBalance: 900.0));
    });

    test('should pass payeeId to repository when creating expense', () async {
      const payeeId = 99;
      when(mockAccountRepo.getAccount(accountId))
          .thenAnswer((_) async => Right(testAccount));

      when(mockTransactionRepo.createTransaction(any))
          .thenAnswer((_) async => Right(TransactionEntity(
                id: 1,
                userId: userId,
                accountId: accountId,
                categoryId: categoryId,
                type: 'expense',
                amount: amount,
                transactionDate: transactionDate,
                isRecurring: false,
                payeeId: payeeId,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));

      when(mockUpdateAccountBalance.call(
              accountId: accountId, newBalance: 900.0))
          .thenAnswer((_) async => Right(testAccount.copyWith(balance: 900.0)));

      final result = await useCase(
        userId: userId,
        accountId: accountId,
        categoryId: categoryId,
        amount: amount,
        transactionDate: transactionDate,
        payeeId: payeeId,
      );

      expect(result.isRight(), true);

      final captured =
          verify(mockTransactionRepo.createTransaction(captureAny)).captured;
      final createdTransaction = captured.first as TransactionEntity;

      expect(createdTransaction.payeeId, payeeId);
    });

    test('should return ValidationFailure when amount is negative', () async {
      final result = await useCase(
        userId: userId,
        accountId: accountId,
        categoryId: categoryId,
        amount: -100.0,
        transactionDate: transactionDate,
      );

      expect(result.isLeft(), true);
      verifyNever(mockTransactionRepo.createTransaction(any));
    });

    test('should return ValidationFailure when date is in future', () async {
      final result = await useCase(
        userId: userId,
        accountId: accountId,
        categoryId: categoryId,
        amount: amount,
        transactionDate: DateTime.now().add(const Duration(days: 1)),
      );

      expect(result.isLeft(), true);
    });

    test('should fail when account not found', () async {
      when(mockAccountRepo.getAccount(accountId)).thenAnswer(
          (_) async => const Left(DatabaseFailure('Account not found')));

      final result = await useCase(
        userId: userId,
        accountId: accountId,
        categoryId: categoryId,
        amount: amount,
        transactionDate: transactionDate,
      );

      expect(result.isLeft(), true);
      verifyNever(mockTransactionRepo.createTransaction(any));
    });

    test('should fail when update balance fails', () async {
      when(mockAccountRepo.getAccount(accountId))
          .thenAnswer((_) async => Right(testAccount));
      when(mockTransactionRepo.createTransaction(any)).thenAnswer((_) async =>
          Right(TransactionEntity(
              id: 1,
              userId: userId,
              accountId: accountId,
              categoryId: categoryId,
              type: 'expense',
              amount: amount,
              transactionDate: transactionDate,
              isRecurring: false,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now())));
      when(mockUpdateAccountBalance.call(
              accountId: accountId, newBalance: 900.0))
          .thenAnswer(
              (_) async => const Left(DatabaseFailure('Update failed')));

      final result = await useCase(
        userId: userId,
        accountId: accountId,
        categoryId: categoryId,
        amount: amount,
        transactionDate: transactionDate,
      );

      expect(result.isLeft(), true);
    });
  });
}
