import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/repositories/user_repository.dart';
import 'package:personal_finance/domain/usecases/account/get_total_balance_usecase.dart';

class MockAccountRepository extends Mock implements AccountRepository {}

class MockTransactionRepository extends Mock implements TransactionRepository {}

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  late GetTotalBalanceUseCase useCase;
  late MockAccountRepository mockAccountRepository;
  late MockTransactionRepository mockTransactionRepository;
  late MockUserRepository mockUserRepository;

  setUp(() {
    mockAccountRepository = MockAccountRepository();
    mockTransactionRepository = MockTransactionRepository();
    mockUserRepository = MockUserRepository();
    useCase = GetTotalBalanceUseCase(
      accountRepository: mockAccountRepository,
      transactionRepository: mockTransactionRepository,
      userRepository: mockUserRepository,
    );
  });

  const tUserId = 1;
  final tUser = UserEntity(
    id: 1,
    fullName: 'Test User',
    birthDate: DateTime(1990, 1, 1),
    country: 'CO',
    currency: 'COP', // Home Currency
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final tAccountCOP = AccountEntity(
    id: 1,
    userId: 1,
    name: 'Cuenta COP',
    type: 'bank',
    balance: 1500000,
    initialBalance: 0,
    currency: 'COP',
    isActive: true,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final tAccountUSD = AccountEntity(
    id: 2,
    userId: 1,
    name: 'Cuenta USD',
    type: 'bank',
    balance: 500,
    initialBalance: 0,
    currency: 'USD',
    isActive: true,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  test('Debe calcular correctamente el balance total convirtiendo USD a COP',
      () async {
    // 1. Mock User (Return COP as home currency)
    when(() => mockUserRepository.getUser(tUserId))
        .thenAnswer((_) async => Right(tUser));

    // 2. Mock Accounts (Return both accounts)
    when(() => mockAccountRepository.getActiveAccounts(tUserId))
        .thenAnswer((_) async => Right([tAccountCOP, tAccountUSD]));

    // 3. Mock Exchange Rate (1 USD = 3671.79 COP)
    when(() =>
            mockTransactionRepository.getExchangeRate(from: 'USD', to: 'COP'))
        .thenAnswer((_) async => const Right(3671.79));

    // Note: COP to COP conversion might be skipped by logic, or return 1.0.
    // Logic checks: if (account.currency == homeCurrency) -> skip conversion.
    // So we don't need to mock COP->COP.

    // 4. Execute
    final result = await useCase(userId: tUserId);

    // 5. Verify
    // Expected: 1,500,000 + (500 * 3671.79)
    // 500 * 3671.79 = 1,835,895
    // Total = 1,500,000 + 1,835,895 = 3,335,895

    expect(result, const Right(3335895.0));

    verify(() =>
            mockTransactionRepository.getExchangeRate(from: 'USD', to: 'COP'))
        .called(1);
    // Ensure it didn't do naive sum (1,500,500)
    expect(result.fold((l) => 0.0, (r) => r), isNot(1500500.0));
  });
}
