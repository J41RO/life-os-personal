import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/domain/repositories/i_user_repository.dart';
import 'package:life_os_finance/domain/usecases/create_account_use_case.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'create_account_test.mocks.dart';

@GenerateMocks([IUserRepository])
void main() {
  late CreateAccountUseCase usecase;
  late MockIUserRepository mockUserRepository;

  setUp(() {
    mockUserRepository = MockIUserRepository();
    usecase = CreateAccountUseCase(mockUserRepository);
  });

  final tAccount = Account(
    id: '1',
    name: 'Test Account',
    type: AccountType.bank,
    currency: 'COP',
    balance: 1000.0,
    isSpendingAccount: true,
  );

  test('should create account in the repository', () async {
    // arrange
    when(
      mockUserRepository.createAccount(any),
    ).thenAnswer((_) async => const Right(null));
    // act
    final result = await usecase(tAccount);
    // assert
    expect(result, const Right(null));
    verify(mockUserRepository.createAccount(tAccount));
    verifyNoMoreInteractions(mockUserRepository);
  });
}
