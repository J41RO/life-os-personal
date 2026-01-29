import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/core/error/failures.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/domain/usecases/create_account_use_case.dart';
import 'package:life_os_finance/presentation/bloc/accounts/create_account_bloc.dart';
import 'package:life_os_finance/presentation/bloc/accounts/create_account_event.dart';
import 'package:life_os_finance/presentation/bloc/accounts/create_account_state.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'create_account_bloc_test.mocks.dart';

@GenerateMocks([CreateAccountUseCase])
void main() {
  late CreateAccountBloc bloc;
  late MockCreateAccountUseCase mockCreateAccountUseCase;

  setUp(() {
    mockCreateAccountUseCase = MockCreateAccountUseCase();
    bloc = CreateAccountBloc(createAccountUseCase: mockCreateAccountUseCase);
  });

  final tAccount = Account(
    id: '1',
    name: 'Test Account',
    type: AccountType.bank,
    currency: 'COP',
    balance: 1000.0,
    isSpendingAccount: true,
  );

  test('initial state should be CreateAccountInitial', () {
    expect(bloc.state, CreateAccountInitial());
  });

  blocTest<CreateAccountBloc, CreateAccountState>(
    'should emit [CreateAccountLoading, CreateAccountSuccess] when creation is successful',
    build: () {
      when(
        mockCreateAccountUseCase(any),
      ).thenAnswer((_) async => const Right(null));
      return bloc;
    },
    act: (bloc) => bloc.add(CreateAccountSubmitted(tAccount)),
    expect: () => [CreateAccountLoading(), CreateAccountSuccess()],
    verify: (_) {
      verify(mockCreateAccountUseCase(tAccount));
    },
  );

  blocTest<CreateAccountBloc, CreateAccountState>(
    'should emit [CreateAccountLoading, CreateAccountError] when creation fails',
    build: () {
      when(
        mockCreateAccountUseCase(any),
      ).thenAnswer((_) async => Left(CacheFailure()));
      return bloc;
    },
    act: (bloc) => bloc.add(CreateAccountSubmitted(tAccount)),
    expect: () => [
      CreateAccountLoading(),
      const CreateAccountError('Error al crear la cuenta. Inténtalo de nuevo.'),
    ],
  );
}
