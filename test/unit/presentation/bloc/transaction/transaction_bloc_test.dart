import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';

import 'package:personal_finance/domain/usecases/transaction/create_expense_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/create_income_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/create_transfer_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/get_monthly_transactions_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/get_transactions_by_account_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/get_transactions_by_category_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/calculate_monthly_expenses_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/calculate_monthly_income_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/update_transaction_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/delete_transaction_usecase.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_bloc.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_event.dart';
import 'package:personal_finance/presentation/bloc/transaction/transaction_state.dart';
import 'package:personal_finance/domain/usecases/transaction/get_transactions_by_type_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/get_exchange_rate_usecase.dart';
import 'package:personal_finance/domain/usecases/transaction/search_transactions_usecase.dart';
import 'package:personal_finance/domain/usecases/user/get_current_user_usecase.dart';
import 'package:personal_finance/core/services/auto_backup_service.dart';
import 'package:personal_finance/domain/usecases/budget/check_budget_threshold_usecase.dart';

import 'transaction_bloc_test.mocks.dart';

@GenerateMocks([
  AutoBackupService,
  CreateExpenseUseCase,
  CreateIncomeUseCase,
  CreateTransferUseCase,
  GetMonthlyTransactionsUseCase,
  GetTransactionsByAccountUseCase,
  GetTransactionsByCategoryUseCase,
  CalculateMonthlyExpensesUseCase,
  CalculateMonthlyIncomeUseCase,
  UpdateTransactionUseCase,
  DeleteTransactionUseCase,
  GetTransactionsByTypeUseCase,
  GetExchangeRateUseCase,
  SearchTransactionsUseCase,
  GetCurrentUserUseCase,
  CheckBudgetThresholdUseCase,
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
  late MockUpdateTransactionUseCase mockUpdateTransaction;
  late MockDeleteTransactionUseCase mockDeleteTransaction;
  late MockGetTransactionsByTypeUseCase mockGetTransactionsByType;
  late MockGetExchangeRateUseCase mockGetExchangeRate;
  late MockSearchTransactionsUseCase mockSearchTransactions;
  late MockGetCurrentUserUseCase mockGetCurrentUser;
  late MockCheckBudgetThresholdUseCase mockCheckBudgetThreshold;
  late MockAutoBackupService mockAutoBackupService;

  setUp(() {
    mockCreateExpense = MockCreateExpenseUseCase();
    mockCreateIncome = MockCreateIncomeUseCase();
    mockCreateTransfer = MockCreateTransferUseCase();
    mockGetMonthlyTransactions = MockGetMonthlyTransactionsUseCase();
    mockGetTransactionsByAccount = MockGetTransactionsByAccountUseCase();
    mockGetTransactionsByCategory = MockGetTransactionsByCategoryUseCase();
    mockCalculateMonthlyExpenses = MockCalculateMonthlyExpensesUseCase();
    mockCalculateMonthlyIncome = MockCalculateMonthlyIncomeUseCase();
    mockUpdateTransaction = MockUpdateTransactionUseCase();
    mockDeleteTransaction = MockDeleteTransactionUseCase();
    mockGetTransactionsByType = MockGetTransactionsByTypeUseCase();
    mockGetExchangeRate = MockGetExchangeRateUseCase();
    mockSearchTransactions = MockSearchTransactionsUseCase();
    mockGetCurrentUser = MockGetCurrentUserUseCase();
    mockCheckBudgetThreshold = MockCheckBudgetThresholdUseCase();
    mockAutoBackupService = MockAutoBackupService();

    // Default stub for auto backup
    when(mockAutoBackupService.performBackup(any)).thenAnswer((_) async => {});

    // Default stubs
    when(mockCalculateMonthlyExpenses.call(
      userId: anyNamed('userId'),
      year: anyNamed('year'),
      month: anyNamed('month'),
      targetCurrency: anyNamed('targetCurrency'),
    )).thenAnswer((_) async => const Right(0.0));

    when(mockCalculateMonthlyIncome.call(
      userId: anyNamed('userId'),
      year: anyNamed('year'),
      month: anyNamed('month'),
      targetCurrency: anyNamed('targetCurrency'),
    )).thenAnswer((_) async => const Right(0.0));

    // Default stub for getCurrentUser - returns a test user
    final testUser = UserEntity(
      id: 1,
      fullName: 'Test User',
      birthDate: DateTime(1990, 1, 1),
      country: 'Colombia',
      currency: 'COP',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    when(mockGetCurrentUser.call()).thenAnswer((_) async => Right(testUser));

    // Default stub for checkBudgetThreshold - returns no alert
    when(mockCheckBudgetThreshold.call(
      userId: anyNamed('userId'),
      categoryId: anyNamed('categoryId'),
      transactionDate: anyNamed('transactionDate'),
    )).thenAnswer((_) async => const Right(
          BudgetThresholdResult(BudgetThresholdStatus.none, ''),
        ));

    bloc = TransactionBloc(
      createExpense: mockCreateExpense,
      createIncome: mockCreateIncome,
      createTransfer: mockCreateTransfer,
      getMonthlyTransactions: mockGetMonthlyTransactions,
      getTransactionsByAccount: mockGetTransactionsByAccount,
      getTransactionsByCategory: mockGetTransactionsByCategory,
      calculateMonthlyExpenses: mockCalculateMonthlyExpenses,
      calculateMonthlyIncome: mockCalculateMonthlyIncome,
      updateTransaction: mockUpdateTransaction,
      deleteTransaction: mockDeleteTransaction,
      getTransactionsByType: mockGetTransactionsByType,
      getExchangeRate: mockGetExchangeRate,
      searchTransactions: mockSearchTransactions,
      getCurrentUser: mockGetCurrentUser,
      checkBudgetThreshold: mockCheckBudgetThreshold,
      autoBackupService: mockAutoBackupService,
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

    test('initial state should be TransactionState()', () {
      expect(bloc.state, const TransactionState());
    });

    group('CreateExpenseEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [loading, success] on success and trigger reload',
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
            isPending: anyNamed('isPending'),
          )).thenAnswer((_) async => Right(testTransaction));

          when(mockGetMonthlyTransactions.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => Right([testTransaction]));

          return bloc;
        },
        act: (bloc) => bloc.add(CreateExpenseEvent(
          userId: 1,
          accountId: 1,
          categoryId: 1,
          amount: 100.0,
          transactionDate: DateTime.now(),
          targetCurrency: 'COP',
        )),
        expect: () => [
          const TransactionState(status: TransactionStatus.loading),
          TransactionState(
            status: TransactionStatus.success,
            lastCreatedTransaction: testTransaction,
            budgetAlertCategoryName: '',
          ),
          TransactionState(
            status: TransactionStatus.success,
            transactions: [testTransaction],
            budgetAlertCategoryName: '',
            // lastCreatedTransaction is null by default copyWith behavior, preventing duplicate alerts
          ),
        ],
      );
    });

    group('GetMonthlyTransactionsEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [loading, success] with transactions',
        build: () {
          when(mockGetMonthlyTransactions.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => Right([testTransaction]));

          when(mockCalculateMonthlyExpenses.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
            targetCurrency: anyNamed('targetCurrency'),
          )).thenAnswer((_) async => const Right(100.0));

          when(mockCalculateMonthlyIncome.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
            targetCurrency: anyNamed('targetCurrency'),
          )).thenAnswer((_) async => const Right(200.0));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetMonthlyTransactionsEvent(
          userId: 1,
          year: 2025,
          month: 1,
          targetCurrency: 'COP',
        )),
        wait: const Duration(milliseconds: 500),
        expect: () => [
          const TransactionState(status: TransactionStatus.loading),
          TransactionState(
            status: TransactionStatus.success,
            transactions: [testTransaction],
          ),
          TransactionState(
            status: TransactionStatus.success,
            transactions: [testTransaction],
            monthlyExpenses: 100.0,
          ),
          TransactionState(
            status: TransactionStatus.success,
            transactions: [testTransaction],
            monthlyExpenses: 100.0,
            monthlyIncome: 200.0,
          ),
        ],
      );
    });

    group('CalculateMonthlyExpensesEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit state with updated monthlyExpenses path (no loading emit)',
        build: () {
          when(mockCalculateMonthlyExpenses.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
            targetCurrency: anyNamed('targetCurrency'),
          )).thenAnswer((_) async => const Right(5000.0));
          return bloc;
        },
        act: (bloc) => bloc.add(const CalculateMonthlyExpensesEvent(
          userId: 1,
          year: 2025,
          month: 1,
          targetCurrency: 'COP',
        )),
        expect: () => [
          const TransactionState(monthlyExpenses: 5000.0),
        ],
      );
    });

    group('UpdateTransactionEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [loading, updated] and trigger reload',
        build: () {
          when(mockUpdateTransaction.call(any))
              .thenAnswer((_) async => Right(testTransaction));

          when(mockGetMonthlyTransactions.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => Right([testTransaction]));

          return bloc;
        },
        act: (bloc) => bloc.add(
            UpdateTransactionEvent(testTransaction, targetCurrency: 'COP')),
        expect: () => [
          const TransactionState(status: TransactionStatus.loading),
          TransactionUpdated(testTransaction),
          TransactionState(
            status: TransactionStatus.success,
            transactions: [testTransaction],
            monthlyExpenses: 0.0,
            monthlyIncome: 0.0,
          ),
        ],
      );
    });

    group('DeleteTransactionEvent', () {
      blocTest<TransactionBloc, TransactionState>(
        'should emit [loading, deleted] and trigger reload',
        build: () {
          when(mockDeleteTransaction.call(any))
              .thenAnswer((_) async => const Right(null));

          when(mockGetMonthlyTransactions.call(
            userId: anyNamed('userId'),
            year: anyNamed('year'),
            month: anyNamed('month'),
          )).thenAnswer((_) async => const Right([]));

          return bloc;
        },
        seed: () => TransactionState(
          status: TransactionStatus.success,
          transactions: [testTransaction],
        ),
        act: (bloc) => bloc.add(const DeleteTransactionEvent(
          transactionId: 1,
          userId: 1,
          year: 2025,
          month: 1,
          targetCurrency: 'COP',
        )),
        expect: () => [
          TransactionState(
            status: TransactionStatus.loading,
            transactions: [testTransaction],
          ),
          const TransactionDeleted(),
          const TransactionState(
            status: TransactionStatus.success,
            transactions: [],
            monthlyExpenses: 0.0,
            monthlyIncome: 0.0,
          ),
        ],
      );
    });
  });
}
