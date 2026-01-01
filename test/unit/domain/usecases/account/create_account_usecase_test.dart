import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/usecases/account/create_account_usecase.dart';

import 'create_account_usecase_test.mocks.dart';

@GenerateMocks([AccountRepository])
void main() {
  late CreateAccountUseCase useCase;
  late MockAccountRepository mockRepository;

  setUp(() {
    mockRepository = MockAccountRepository();
    useCase = CreateAccountUseCase(mockRepository);
  });

  group('CreateAccountUseCase', () {
    const userId = 1;
    const accountName = 'Banco Davivienda';
    const accountType = 'bank';
    const initialBalance = 1000.0;
    const currency = 'COP';

    test('should create account successfully', () async {
      // Arrange
      when(mockRepository.getAccountsByUser(userId))
          .thenAnswer((_) async => const Right([]));
      when(mockRepository.createAccount(any))
          .thenAnswer((_) async => Right(AccountEntity(
                id: 1,
                userId: userId,
                name: accountName,
                type: accountType,
                balance: initialBalance,
                initialBalance: initialBalance,
                currency: currency,
                isActive: true,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));

      // Act
      final result = await useCase(
        userId: userId,
        name: accountName,
        type: accountType,
        initialBalance: initialBalance,
        currency: currency,
      );

      // Assert
      expect(result.isRight(), true);
      verify(mockRepository.getAccountsByUser(userId));
      verify(mockRepository.createAccount(any));
    });

    test('should return ValidationFailure when name is empty', () async {
      // Act
      final result = await useCase(
        userId: userId,
        name: '',
        type: accountType,
        initialBalance: initialBalance,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
      verifyNever(mockRepository.createAccount(any));
    });

    test('should return ValidationFailure when balance is negative', () async {
      // Act
      final result = await useCase(
        userId: userId,
        name: accountName,
        type: accountType,
        initialBalance: -100.0,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should return ValidationFailure when type is invalid', () async {
      // Act
      final result = await useCase(
        userId: userId,
        name: accountName,
        type: 'invalid_type',
        initialBalance: initialBalance,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('should return ValidationFailure when name already exists', () async {
      // Arrange
      final existingAccount = AccountEntity(
        id: 1,
        userId: userId,
        name: accountName,
        type: accountType,
        balance: 500.0,
        initialBalance: 500.0,
        currency: currency,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      when(mockRepository.getAccountsByUser(userId))
          .thenAnswer((_) async => Right([existingAccount]));

      // Act
      final result = await useCase(
        userId: userId,
        name: accountName,
        type: accountType,
        initialBalance: initialBalance,
        currency: currency,
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<ValidationFailure>());
          expect(
            (failure as ValidationFailure).message,
            contains('already exists'),
          );
        },
        (_) => fail('Should return failure'),
      );
      verifyNever(mockRepository.createAccount(any));
    });

    test('should trim whitespace from name', () async {
      // Arrange
      when(mockRepository.getAccountsByUser(userId))
          .thenAnswer((_) async => const Right([]));
      when(mockRepository.createAccount(any))
          .thenAnswer((_) async => Right(AccountEntity(
                id: 1,
                userId: userId,
                name: accountName,
                type: accountType,
                balance: initialBalance,
                initialBalance: initialBalance,
                currency: currency,
                isActive: true,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));

      // Act
      await useCase(
        userId: userId,
        name: '  $accountName  ',
        type: accountType,
        initialBalance: initialBalance,
        currency: currency,
      );

      // Assert
      verify(mockRepository.createAccount(
        argThat(predicate<AccountEntity>(
          (account) => account.name == accountName,
        )),
      ));
    });
  });
}
