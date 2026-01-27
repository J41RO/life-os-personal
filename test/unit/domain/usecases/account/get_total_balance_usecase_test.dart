import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:personal_finance/core/errors/failures.dart';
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

  group('GetTotalBalanceUseCase', () {
    const userId = 1;

    test('should calculate total balance correctly with currency conversion',
        () async {
      // Arrange
      final user = UserEntity(
        id: userId,
        fullName: 'Test User',
        birthDate: DateTime(1990),
        country: 'Colombia',
        currency: 'COP', // Home Currency
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final accounts = [
        AccountEntity(
            id: 1,
            userId: userId,
            name: 'COP Account',
            type: 'bank',
            balance: 1000.0,
            initialBalance: 0,
            currency: 'COP', // Same as Home
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
        AccountEntity(
            id: 2,
            userId: userId,
            name: 'USD Account',
            type: 'bank',
            balance: 100.0,
            initialBalance: 0,
            currency: 'USD', // Foreign
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
      ];

      when(() => mockAccountRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => Right(accounts));
      when(() => mockUserRepository.getUser(userId))
          .thenAnswer((_) async => Right(user));
      when(() =>
              mockTransactionRepository.getExchangeRate(from: 'USD', to: 'COP'))
          .thenAnswer((_) async => const Right(4000.0)); // 1 USD = 4000 COP

      // Act
      final result = await useCase(userId: userId);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return total'),
        (total) {
          // 1000 COP + (100 USD * 4000) = 1000 + 400,000 = 401,000
          expect(total, 401000.0);
        },
      );
    });

    test('should return 0 when no accounts exist', () async {
      // Arrange
      when(() => mockAccountRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => const Right([]));

      // Act
      final result = await useCase(userId: userId);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return total'),
        (total) => expect(total, 0.0),
      );
    });

    test('should handle multiple currencies (3+) correctly', () async {
      // Arrange
      final user = UserEntity(
        id: userId,
        fullName: 'Test User',
        birthDate: DateTime(1990),
        country: 'Colombia',
        currency: 'COP',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final accounts = [
        AccountEntity(
            id: 1,
            userId: userId,
            name: 'COP Account',
            type: 'bank',
            balance: 1000000.0,
            initialBalance: 0,
            currency: 'COP',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
        AccountEntity(
            id: 2,
            userId: userId,
            name: 'USD Account',
            type: 'bank',
            balance: 500.0,
            initialBalance: 0,
            currency: 'USD',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
        AccountEntity(
            id: 3,
            userId: userId,
            name: 'EUR Account',
            type: 'bank',
            balance: 200.0,
            initialBalance: 0,
            currency: 'EUR',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
      ];

      when(() => mockAccountRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => Right(accounts));
      when(() => mockUserRepository.getUser(userId))
          .thenAnswer((_) async => Right(user));
      when(() =>
              mockTransactionRepository.getExchangeRate(from: 'USD', to: 'COP'))
          .thenAnswer((_) async => const Right(4000.0)); // 1 USD = 4000 COP
      when(() =>
              mockTransactionRepository.getExchangeRate(from: 'EUR', to: 'COP'))
          .thenAnswer((_) async => const Right(4500.0)); // 1 EUR = 4500 COP

      // Act
      final result = await useCase(userId: userId);

      // Assert
      // Expected: 1,000,000 + (500 * 4000) + (200 * 4500)
      // = 1,000,000 + 2,000,000 + 900,000 = 3,900,000
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return total'),
        (total) => expect(total, 3900000.0),
      );
    });

    test('should NOT do naive sum when currencies differ', () async {
      // Arrange
      final user = UserEntity(
        id: userId,
        fullName: 'Test User',
        birthDate: DateTime(1990),
        country: 'Colombia',
        currency: 'COP',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final accounts = [
        AccountEntity(
            id: 1,
            userId: userId,
            name: 'COP Account',
            type: 'bank',
            balance: 1500000.0,
            initialBalance: 0,
            currency: 'COP',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
        AccountEntity(
            id: 2,
            userId: userId,
            name: 'USD Account',
            type: 'bank',
            balance: 500.0,
            initialBalance: 0,
            currency: 'USD',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
      ];

      when(() => mockAccountRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => Right(accounts));
      when(() => mockUserRepository.getUser(userId))
          .thenAnswer((_) async => Right(user));
      when(() =>
              mockTransactionRepository.getExchangeRate(from: 'USD', to: 'COP'))
          .thenAnswer((_) async => const Right(3671.79));

      // Act
      final result = await useCase(userId: userId);

      // Assert - Should NOT be naive sum (1,500,000 + 500 = 1,500,500)
      result.fold(
        (_) => fail('Should return total'),
        (total) {
          // Naive sum would be 1,500,500 - this should NOT happen
          expect(total, isNot(1500500.0));
          // Correct: 1,500,000 + (500 * 3671.79) = 3,335,895
          expect(total, closeTo(3335895.0, 0.01));
        },
      );
    });

    test('should sum directly when all accounts use same currency', () async {
      // Arrange
      final user = UserEntity(
        id: userId,
        fullName: 'Test User',
        birthDate: DateTime(1990),
        country: 'Colombia',
        currency: 'COP',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final accounts = [
        AccountEntity(
            id: 1,
            userId: userId,
            name: 'COP Account 1',
            type: 'bank',
            balance: 500000.0,
            initialBalance: 0,
            currency: 'COP',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
        AccountEntity(
            id: 2,
            userId: userId,
            name: 'COP Account 2',
            type: 'savings',
            balance: 300000.0,
            initialBalance: 0,
            currency: 'COP',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
      ];

      when(() => mockAccountRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => Right(accounts));
      when(() => mockUserRepository.getUser(userId))
          .thenAnswer((_) async => Right(user));

      // Act
      final result = await useCase(userId: userId);

      // Assert - Direct sum since same currency
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return total'),
        (total) => expect(total, 800000.0),
      );

      // Verify no exchange rate calls were made
      verifyNever(
          () => mockTransactionRepository.getExchangeRate(from: any(named: 'from'), to: any(named: 'to')));
    });

    test('should return error when exchange rate API fails', () async {
      // Arrange
      final user = UserEntity(
        id: userId,
        fullName: 'Test User',
        birthDate: DateTime(1990),
        country: 'Colombia',
        currency: 'COP',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final accounts = [
        AccountEntity(
            id: 1,
            userId: userId,
            name: 'COP Account',
            type: 'bank',
            balance: 1000.0,
            initialBalance: 0,
            currency: 'COP',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
        AccountEntity(
            id: 2,
            userId: userId,
            name: 'USD Account',
            type: 'bank',
            balance: 100.0,
            initialBalance: 0,
            currency: 'USD',
            isActive: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now()),
      ];

      when(() => mockAccountRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => Right(accounts));
      when(() => mockUserRepository.getUser(userId))
          .thenAnswer((_) async => Right(user));
      // API fails - returns Left
      when(() =>
              mockTransactionRepository.getExchangeRate(from: 'USD', to: 'COP'))
          .thenAnswer((_) async => const Left(
              ServerFailure('Network error')));

      // Act
      final result = await useCase(userId: userId);

      // Assert - Should return error instead of incorrect fallback
      // This prevents showing wrong totals when exchange rates are unavailable
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Should return failure when exchange rate unavailable'),
      );
    });
  });
}
