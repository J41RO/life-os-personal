import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/usecases/account/create_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/get_user_accounts_usecase.dart';
import 'package:personal_finance/domain/usecases/account/update_account_balance_usecase.dart';
import 'package:personal_finance/domain/usecases/account/get_total_balance_usecase.dart';
import 'package:personal_finance/domain/usecases/account/deactivate_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/update_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/delete_account_usecase.dart';
import 'package:personal_finance/presentation/bloc/account/account_bloc.dart';
import 'package:personal_finance/presentation/bloc/account/account_event.dart';
import 'package:personal_finance/presentation/bloc/account/account_state.dart';

import 'account_bloc_test.mocks.dart';

@GenerateMocks([
  CreateAccountUseCase,
  GetUserAccountsUseCase,
  UpdateAccountBalanceUseCase,
  GetTotalBalanceUseCase,
  DeactivateAccountUseCase,
  UpdateAccountUseCase,
  DeleteAccountUseCase,
])
void main() {
  late AccountBloc bloc;
  late MockCreateAccountUseCase mockCreateAccount;
  late MockGetUserAccountsUseCase mockGetUserAccounts;
  late MockUpdateAccountBalanceUseCase mockUpdateAccountBalance;
  late MockGetTotalBalanceUseCase mockGetTotalBalance;
  late MockDeactivateAccountUseCase mockDeactivateAccount;
  late MockUpdateAccountUseCase mockUpdateAccount;
  late MockDeleteAccountUseCase mockDeleteAccount;

  setUp(() {
    mockCreateAccount = MockCreateAccountUseCase();
    mockGetUserAccounts = MockGetUserAccountsUseCase();
    mockUpdateAccountBalance = MockUpdateAccountBalanceUseCase();
    mockGetTotalBalance = MockGetTotalBalanceUseCase();
    mockDeactivateAccount = MockDeactivateAccountUseCase();
    mockUpdateAccount = MockUpdateAccountUseCase();
    mockDeleteAccount = MockDeleteAccountUseCase();

    // Default stub for getTotalBalance (called by GetUserAccountsEvent)
    when(mockGetTotalBalance.call(
      userId: anyNamed('userId'),
      includeInactive: anyNamed('includeInactive'),
    )).thenAnswer((_) async => const Right(0.0));

    bloc = AccountBloc(
      createAccount: mockCreateAccount,
      getUserAccounts: mockGetUserAccounts,
      updateAccountBalance: mockUpdateAccountBalance,
      getTotalBalance: mockGetTotalBalance,
      deactivateAccount: mockDeactivateAccount,
      updateAccount: mockUpdateAccount,
      deleteAccount: mockDeleteAccount,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('AccountBloc', () {
    final testAccount = AccountEntity(
      id: 1,
      userId: 1,
      name: 'Test Account',
      type: 'bank',
      balance: 1000.0,
      initialBalance: 1000.0,
      currency: 'COP',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('initial state should be AccountInitial', () {
      expect(bloc.state, const AccountInitial());
    });

    group('GetUserAccountsEvent', () {
      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, AccountsLoaded] on success',
        build: () {
          when(mockGetUserAccounts.call(
            userId: anyNamed('userId'),
            activeOnly: anyNamed('activeOnly'),
          )).thenAnswer((_) async => Right([testAccount]));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetUserAccountsEvent(userId: 1)),
        expect: () => [
          const AccountLoading(),
          AccountsLoaded([testAccount], totalBalance: 0.0),
        ],
      );

      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, AccountError] on failure',
        build: () {
          when(mockGetUserAccounts.call(
            userId: anyNamed('userId'),
            activeOnly: anyNamed('activeOnly'),
          )).thenAnswer(
            (_) async => const Left(DatabaseFailure('Database error')),
          );
          return bloc;
        },
        act: (bloc) => bloc.add(const GetUserAccountsEvent(userId: 1)),
        expect: () => [
          const AccountLoading(),
          const AccountError('Database error'),
        ],
      );
    });

    group('CreateAccountEvent', () {
      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, AccountCreated] on success',
        build: () {
          when(mockCreateAccount.call(
            userId: anyNamed('userId'),
            name: anyNamed('name'),
            type: anyNamed('type'),
            initialBalance: anyNamed('initialBalance'),
            currency: anyNamed('currency'),
            icon: anyNamed('icon'),
            color: anyNamed('color'),
          )).thenAnswer((_) async => Right(testAccount));

          // Stub GetUserAccounts because it is triggered automatically
          when(mockGetUserAccounts.call(
            userId: anyNamed('userId'),
            activeOnly: anyNamed('activeOnly'),
          )).thenAnswer((_) async => Right([testAccount]));

          return bloc;
        },
        act: (bloc) => bloc.add(const CreateAccountEvent(
          userId: 1,
          name: 'Test Account',
          type: 'bank',
          initialBalance: 1000.0,
          currency: 'COP',
        )),
        expect: () => [
          const AccountLoading(),
          AccountCreated(testAccount),
          const AccountLoading(),
          AccountsLoaded([testAccount], totalBalance: 0.0),
        ],
      );
    });

    group('UpdateAccountBalanceEvent', () {
      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, AccountBalanceUpdated] on success',
        build: () {
          when(mockUpdateAccountBalance.call(
            accountId: anyNamed('accountId'),
            newBalance: anyNamed('newBalance'),
          )).thenAnswer((_) async => Right(testAccount));
          return bloc;
        },
        act: (bloc) => bloc.add(const UpdateAccountBalanceEvent(
          accountId: 1,
          newBalance: 2000.0,
        )),
        expect: () => [
          const AccountLoading(),
          AccountBalanceUpdated(testAccount),
        ],
      );
    });

    group('GetTotalBalanceEvent', () {
      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, TotalBalanceLoaded] on success',
        build: () {
          when(mockGetTotalBalance.call(
            userId: anyNamed('userId'),
            includeInactive: anyNamed('includeInactive'),
          )).thenAnswer((_) async => const Right(5000.0));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetTotalBalanceEvent(userId: 1)),
        expect: () => [
          const AccountLoading(),
          const TotalBalanceLoaded(5000.0),
        ],
      );
    });

    group('DeactivateAccountEvent', () {
      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, AccountDeactivated] on success',
        build: () {
          when(mockDeactivateAccount.call(accountId: anyNamed('accountId')))
              .thenAnswer((_) async => Right(testAccount));
          return bloc;
        },
        act: (bloc) => bloc.add(const DeactivateAccountEvent(1)),
        expect: () => [
          const AccountLoading(),
          AccountDeactivated(testAccount),
        ],
      );
    });

    group('UpdateAccountEvent', () {
      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, AccountUpdated, AccountLoading, AccountsLoaded] on success',
        build: () {
          when(mockUpdateAccount.call(any))
              .thenAnswer((_) async => Right(testAccount));

          when(mockGetUserAccounts.call(
            userId: anyNamed('userId'),
            activeOnly: anyNamed('activeOnly'),
          )).thenAnswer((_) async => Right([testAccount]));

          return bloc;
        },
        act: (bloc) => bloc.add(UpdateAccountEvent(
          account: testAccount,
          userId: 1,
        )),
        expect: () => [
          const AccountLoading(),
          AccountUpdated(testAccount),
          const AccountLoading(),
          AccountsLoaded([testAccount], totalBalance: 0.0),
        ],
      );
    });

    group('DeleteAccountEvent', () {
      blocTest<AccountBloc, AccountState>(
        'should emit [AccountLoading, AccountDeleted, AccountLoading, AccountsLoaded] on success',
        build: () {
          when(mockDeleteAccount.call(any))
              .thenAnswer((_) async => const Right(null));

          when(mockGetUserAccounts.call(
            userId: anyNamed('userId'),
            activeOnly: anyNamed('activeOnly'),
          )).thenAnswer((_) async => Right([testAccount]));

          return bloc;
        },
        act: (bloc) => bloc.add(const DeleteAccountEvent(
          accountId: 1,
          userId: 1,
        )),
        expect: () => [
          const AccountLoading(),
          const AccountDeleted(),
          const AccountLoading(),
          AccountsLoaded([testAccount], totalBalance: 0.0),
        ],
      );
    });
  });
}
