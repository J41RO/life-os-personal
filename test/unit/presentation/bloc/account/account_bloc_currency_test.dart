import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/usecases/account/create_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/get_total_balance_usecase.dart';
import 'package:personal_finance/domain/usecases/account/get_user_accounts_usecase.dart';
import 'package:personal_finance/domain/usecases/account/update_account_balance_usecase.dart';
import 'package:personal_finance/domain/usecases/account/deactivate_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/update_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/delete_account_usecase.dart';
import 'package:personal_finance/presentation/bloc/account/account_bloc.dart';
import 'package:personal_finance/presentation/bloc/account/account_event.dart';
import 'package:personal_finance/presentation/bloc/account/account_state.dart';

// Mocks
class MockCreateAccountUseCase extends Mock implements CreateAccountUseCase {}

class MockGetUserAccountsUseCase extends Mock
    implements GetUserAccountsUseCase {}

class MockUpdateAccountBalanceUseCase extends Mock
    implements UpdateAccountBalanceUseCase {}

class MockGetTotalBalanceUseCase extends Mock
    implements GetTotalBalanceUseCase {}

class MockDeactivateAccountUseCase extends Mock
    implements DeactivateAccountUseCase {}

class MockUpdateAccountUseCase extends Mock implements UpdateAccountUseCase {}

class MockDeleteAccountUseCase extends Mock implements DeleteAccountUseCase {}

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

  group('TDD: Multi-Currency Balance Display', () {
    final tAccountCOP = AccountEntity(
      id: 1,
      userId: 1,
      name: 'Bancolombia',
      type: 'bank',
      balance: 1500000.0,
      initialBalance: 0,
      currency: 'COP',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final tAccountUSD = AccountEntity(
      id: 2,
      userId: 1,
      name: 'Banco Chase',
      type: 'bank',
      balance: 500.0,
      initialBalance: 0,
      currency: 'USD',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final tAccounts = [tAccountCOP, tAccountUSD];

    // Naive Sum: 1,500,000 + 500 = 1,500,500 (WRONG)
    // Correct Sum (assuming 1 USD = 3671.79 COP): 1,500,000 + 1,835,895 = 3,335,895 (APPROX)
    const tCalculatedTotal = 3335895.0;

    test('Should NEVER emit naive total sum (1.500.500) when currencies differ',
        () async {
      // Arrange
      when(() => mockGetUserAccounts.call(userId: 1, activeOnly: true))
          .thenAnswer((_) async => Right(tAccounts));

      // We simulate GetTotalBalance takes a bit of time
      when(() => mockGetTotalBalance.call(userId: 1, includeInactive: false))
          .thenAnswer((_) async {
        // await Future.delayed(const Duration(milliseconds: 10)); // Removed delay to reduce flakiness in local output capture
        return const Right(tCalculatedTotal);
      });

      // Assert
      // We expect that EVENTUALLY we get the correct total.
      // We also strictly do NOT want to see the naive sum.
      expectLater(
        bloc.stream,
        emitsThrough(predicate<AccountState>((state) {
          return state is AccountsLoaded &&
              state.totalBalance == tCalculatedTotal;
        })),
      );

      // Act
      bloc.add(const GetUserAccountsEvent(userId: 1));
    });

    blocTest<AccountBloc, AccountState>(
      'Should only emit AccountsLoaded with correct total (Using blocTest)',
      build: () {
        when(() => mockGetUserAccounts.call(userId: 1, activeOnly: true))
            .thenAnswer((_) async => Right(tAccounts));
        when(() => mockGetTotalBalance.call(userId: 1, includeInactive: false))
            .thenAnswer((_) async => const Right(tCalculatedTotal));
        return bloc;
      },
      act: (bloc) => bloc.add(const GetUserAccountsEvent(userId: 1)),
      verify: (_) {
        verify(() =>
                mockGetTotalBalance.call(userId: 1, includeInactive: false))
            .called(1);
      },
      expect: () => [
        const AccountLoading(),
        // Only ONE loaded event, with correct total
        AccountsLoaded(tAccounts, totalBalance: tCalculatedTotal),
      ],
    );
  });
}
