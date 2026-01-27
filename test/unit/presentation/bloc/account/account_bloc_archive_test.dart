import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:personal_finance/presentation/bloc/account/account_bloc.dart';
import 'package:personal_finance/presentation/bloc/account/account_event.dart';
import 'package:personal_finance/presentation/bloc/account/account_state.dart';
import 'package:personal_finance/domain/usecases/account/deactivate_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/create_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/get_user_accounts_usecase.dart';
import 'package:personal_finance/domain/usecases/account/update_account_balance_usecase.dart';
import 'package:personal_finance/domain/usecases/account/get_total_balance_usecase.dart';
import 'package:personal_finance/domain/usecases/account/update_account_usecase.dart';
import 'package:personal_finance/domain/usecases/account/delete_account_usecase.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/core/errors/failures.dart';

// Mocks
class MockDeactivateAccountUseCase extends Mock
    implements DeactivateAccountUseCase {}

class MockCreateAccountUseCase extends Mock implements CreateAccountUseCase {}

class MockGetUserAccountsUseCase extends Mock
    implements GetUserAccountsUseCase {}

class MockUpdateAccountBalanceUseCase extends Mock
    implements UpdateAccountBalanceUseCase {}

class MockGetTotalBalanceUseCase extends Mock
    implements GetTotalBalanceUseCase {}

class MockUpdateAccountUseCase extends Mock implements UpdateAccountUseCase {}

class MockDeleteAccountUseCase extends Mock implements DeleteAccountUseCase {}

void main() {
  late AccountBloc accountBloc;
  late MockDeactivateAccountUseCase mockDeactivateAccountUseCase;
  // Other mocks needed for constructor
  late MockCreateAccountUseCase mockCreateAccountUseCase;
  late MockGetUserAccountsUseCase mockGetUserAccountsUseCase;
  late MockUpdateAccountBalanceUseCase mockUpdateAccountBalanceUseCase;
  late MockGetTotalBalanceUseCase mockGetTotalBalanceUseCase;
  late MockUpdateAccountUseCase mockUpdateAccountUseCase;
  late MockDeleteAccountUseCase mockDeleteAccountUseCase;

  setUp(() {
    mockDeactivateAccountUseCase = MockDeactivateAccountUseCase();
    mockCreateAccountUseCase = MockCreateAccountUseCase();
    mockGetUserAccountsUseCase = MockGetUserAccountsUseCase();
    mockUpdateAccountBalanceUseCase = MockUpdateAccountBalanceUseCase();
    mockGetTotalBalanceUseCase = MockGetTotalBalanceUseCase();
    mockUpdateAccountUseCase = MockUpdateAccountUseCase();
    mockDeleteAccountUseCase = MockDeleteAccountUseCase();

    accountBloc = AccountBloc(
      deactivateAccount: mockDeactivateAccountUseCase,
      createAccount: mockCreateAccountUseCase,
      getUserAccounts: mockGetUserAccountsUseCase,
      updateAccountBalance: mockUpdateAccountBalanceUseCase,
      getTotalBalance: mockGetTotalBalanceUseCase,
      updateAccount: mockUpdateAccountUseCase,
      deleteAccount: mockDeleteAccountUseCase,
    );
  });

  group('DeactivateAccount (Soft Delete) - AccountBloc', () {
    test('initial state should be AccountInitial', () {
      expect(accountBloc.state, isA<AccountInitial>());
    });

    final tAccount = AccountEntity(
      id: 1,
      userId: 1,
      name: 'Test Account',
      type: 'bank',
      balance: 100,
      initialBalance: 100,
      currency: 'USD',
      isActive: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    blocTest<AccountBloc, AccountState>(
      'emits [AccountLoading, AccountDeactivated] when DeactivateAccountEvent is successful',
      build: () {
        when(() => mockDeactivateAccountUseCase(accountId: 1))
            .thenAnswer((_) async => Right(tAccount));
        return accountBloc;
      },
      act: (bloc) => bloc.add(const DeactivateAccountEvent(1)),
      expect: () => [
        const AccountLoading(),
        AccountDeactivated(tAccount),
      ],
      verify: (_) {
        verify(() => mockDeactivateAccountUseCase(accountId: 1)).called(1);
      },
    );

    blocTest<AccountBloc, AccountState>(
      'emits [AccountLoading, AccountError] when DeactivateAccountEvent fails',
      build: () {
        when(() => mockDeactivateAccountUseCase(accountId: 1)).thenAnswer(
            (_) async => const Left(ServerFailure('Error al archivar')));
        return accountBloc;
      },
      act: (bloc) => bloc.add(const DeactivateAccountEvent(1)),
      expect: () => [
        const AccountLoading(),
        const AccountError('Error al archivar'),
      ],
    );
  });
}
