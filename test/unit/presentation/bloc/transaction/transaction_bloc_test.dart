import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/transaction/create_expense_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/create_income_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/create_transfer_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/get_monthly_transactions_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/get_transactions_by_account_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/get_transactions_by_category_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/calculate_monthly_expenses_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/calculate_monthly_income_usecase.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_bloc.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_event.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_state.dart';

import 'transaction_bloc_test.mocks.dart';

@GenerateMocks([
  CreateExpenseUseCase,
  CreateIncomeUseCase,
  CreateTransferUseCase,
  GetMonthlyTransactionsUseCase,
  GetTransactionsByAccountUseCase,
  GetTransactionsByCategoryUseCase,
  CalculateMonthlyExpensesUseCase,
  CalculateMonthlyIncomeUseCase,
  TransactionRepository,
])
void main() {
  late TransactionBloc bloc;
  late MockCreateExpenseUseCase mockCreateExpense;
  late MockCreateIncomeUseCase mockCreateIncome;
  late MockCreateTransferUseCase mockCreateTransfer;
  late MockGetMonthlyTransactionsUseCase mockGetMonthlyTransactions;
  late MockGetTransactionsByAccountUseCase mockGetTransactionsByAccount;
  late MockGetTransactionsByCategoryUseCase mockGetTransactionsByCategory;
  late MockCalculateMonthlyExpensesUseCase mockCalculateMonthlyExpenses;
  late MockCalculateMonthlyIncomeUseCase mockCalculateMonthlyIncome;
  late MockTransactionRepository mockTransactionRepository;

  setUp(() {
    mockCreateExpense = MockCreateExpenseUseCase();
    mockCreateIncome = MockCreateIncomeUseCase();
    mockCreateTransfer = MockCreateTransferUseCase();
    mockGetMonthlyTransactions = MockGetMonthlyTransactionsUseCase();
    mockGetTransactionsByAccount = MockGetTransactionsByAccountUseCase();
    mockGetTransactionsByCategory = MockGetTransactionsByCategoryUseCase();
    mockCalculateMonthlyExpenses = MockCalculateMonthlyExpensesUseCase();
    mockCalculateMonthlyIncome = MockCalculateMonthlyIncomeUseCase();
    mockTransactionRepository = MockTransactionRepository();

    bloc = TransactionBloc(
      createExpense: mockCreateExpense,
      createIncome: mockCreateIncome,
      createTransfer: mockCreateTransfer,
      getMonthlyTransactions: mockGetMonthlyTransactions,
      getTransactionsByAccount: mockGetTransactionsByAccount,
      getTransactionsByCategory: mockGetTransactionsByCategory,
      calculateMonthlyExpenses: mockCalculateMonthlyExpenses,
      calculateMonthlyIncome: mockCalculateMonthlyIncome,
      transactionRepository: mockTransactionRepository,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('TransactionBloc', () {
    final testTransaction = TransactionEntity(
      id: 1,
      userId: 1,
      accountId: 1,
      categoryId: 1,
      type: 'expense',
      amount: 100.0,
      transactionDate: DateTime.now(),
      isRecurring: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('initial state should be TransactionInitial', () {
      expect(bloc.state, const TransactionInitial());
    });

    group('CreateExpenseEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, TransactionCreated] on success',
        build: () {
          when(mockCreateExpense.call(
            userId: anyNamed('userId'),
            accountId: anyNamed('accountId'),
            categoryId: anyNamed('categoryId'),
            amount: anyNamed('amount'),
            transactionDate: anyNamed('transactionDate'),
            description: anyNamed('description'),
            notes: anyNamed('notes'),
            tags: anyNamed('tags'),
            isRecurring: anyNamed('isRecurring'),
          )).thenAnswer((_) async => Right(testTransaction));
          return bloc;
        },
        act: (bloc) => bloc.add(CreateExpenseEvent(
          userId: 1,
          accountId: 1,
          categoryId: 1,
          amount: 100.0,
          transactionDate: DateTime.now(),
        )),
        expect: () => [
          const TransactionLoading(),
          TransactionCreated(transaction: testTransaction, type: 'expense'),
        ],
      );

      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, TransactionError] on failure',
        build: () {
          when(mockCreateExpense.call(
            userId: anyNamed('userId'),
            accountId: anyNamed('accountId'),
            categoryId: anyNamed('categoryId'),
            amount: anyNamed('amount'),
            transactionDate: anyNamed('transactionDate'),
            description: anyNamed('description'),
            notes: anyNamed('notes'),
            tags: anyNamed('tags'),
            isRecurring: anyNamed('isRecurring'),
          )).thenAnswer((_) async => const Left(DatabaseFailure('Error')));
          return bloc;
        },
        act: (bloc) => bloc.add(CreateExpenseEvent(
          userId: 1,
          accountId: 1,
          categoryId: 1,
          amount: 100.0,
          transactionDate: DateTime.now(),
        )),
        expect: () => [
          const TransactionLoading(),
          const TransactionError('Error'),
        ],
      );
    });

    group('CreateIncomeEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, TransactionCreated] on success',
        build: () {
          when(mockCreateIncome.call(
            userId: anyNamed('userId'),
            accountId: anyNamed('accountId'),
            categoryId: anyNamed('categoryId'),
            amount: anyNamed('amount'),
            transactionDate: anyNamed('transactionDate'),
            description: anyNamed('description'),
            notes: anyNamed('notes'),
            tags: anyNamed('tags'),
            isRecurring: anyNamed('isRecurring'),
          )).thenAnswer(
            (_) async => Right(testTransaction.copyWith(type: 'income')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(CreateIncomeEvent(
          userId: 1,
          accountId: 1,
          categoryId: 1,
          amount: 100.0,
          transactionDate: DateTime.now(),
        )),
        expect: () => [
          const TransactionLoading(),
          isA<TransactionCreated>(),
        ],
      );
    });

    group('CreateTransferEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, TransactionCreated] on success',
        build: () {
          when(mockCreateTransfer.call(
            userId: anyNamed('userId'),
            fromAccountId: anyNamed('fromAccountId'),
            toAccountId: anyNamed('toAccountId'),
            amount: anyNamed('amount'),
            transactionDate: anyNamed('transactionDate'),
            description: anyNamed('description'),
            notes: anyNamed('notes'),
            categoryId: anyNamed('categoryId'),
          )).thenAnswer(
            (_) async => Right(testTransaction.copyWith(type: 'transfer')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(CreateTransferEvent(
          userId: 1,
          fromAccountId: 1,
          toAccountId: 2,
          amount: 100.0,
          transactionDate: DateTime.now(),
        )),
        expect: () => [
          const TransactionLoading(),
          isA<TransactionCreated>(),
        ],
      );
    });

    group('GetMonthlyTransactionsEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, MonthlyTransactionsLoaded] on success',
        build: () {
          when(mockGetMonthlyTransactions.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => Right([testTransaction]));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetMonthlyTransactionsEvent(
          userId: 1,
          year: 2025,
          month: 1,
        )),
        expect: () => [
          const TransactionLoading(),
          isA<MonthlyTransactionsLoaded>(),
        ],
      );

      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, TransactionsEmpty] when no transactions',
        build: () {
          when(mockGetMonthlyTransactions.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => const Right([]));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetMonthlyTransactionsEvent(
          userId: 1,
          year: 2025,
          month: 1,
        )),
        expect: () => [
          const TransactionLoading(),
          const TransactionsEmpty(),
        ],
      );
    });

    group('CalculateMonthlyExpensesEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, MonthlyExpensesCalculated] on success',
        build: () {
          when(mockCalculateMonthlyExpenses.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => const Right(5000.0));
          return bloc;
        },
        act: (bloc) => bloc.add(const CalculateMonthlyExpensesEvent(
          userId: 1,
          year: 2025,
          month: 1,
        )),
        expect: () => [
          const TransactionLoading(),
          const MonthlyExpensesCalculated(
            totalExpenses: 5000.0,
            year: 2025,
            month: 1,
          ),
        ],
      );
    });

    group('CalculateMonthlyIncomeEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, MonthlyIncomeCalculated] on success',
        build: () {
          when(mockCalculateMonthlyIncome.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => const Right(10000.0));
          return bloc;
        },
        act: (bloc) => bloc.add(const CalculateMonthlyIncomeEvent(
          userId: 1,
          year: 2025,
          month: 1,
        )),
        expect: () => [
          const TransactionLoading(),
          const MonthlyIncomeCalculated(
            totalIncome: 10000.0,
            year: 2025,
            month: 1,
          ),
        ],
      );
    });

    group('DeleteTransactionEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [TransactionLoading, TransactionDeleted] on success',
        build: () {
          when(mockTransactionRepository.deleteTransaction(any))
              .thenAnswer((_) async => const Right(null));
          return bloc;
        },
        act: (bloc) => bloc.add(const DeleteTransactionEvent(1)),
        expect: () => [
          const TransactionLoading(),
          const TransactionDeleted(1),
        ],
      );
    });
  });
}
