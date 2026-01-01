import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/usecases/account/deactivate_account_usecase.dart';

import 'deactivate_account_usecase_test.mocks.dart';

@GenerateMocks([AccountRepository])
void main() {
  late DeactivateAccountUseCase useCase;
  late MockAccountRepository mockRepository;

  setUp(() {
    mockRepository = MockAccountRepository();
    useCase = DeactivateAccountUseCase(mockRepository);
  });

  group('DeactivateAccountUseCase', () {
    const accountId = 1;
    final testAccount = AccountEntity(
      id: accountId,
      userId: 1,
      name: 'Account 1',
      type: 'bank',
      balance: 1000.0,
      initialBalance: 1000.0,
      currency: 'COP',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should deactivate account successfully', () async {
      // Arrange
      when(mockRepository.getAccount(accountId))
          .thenAnswer((_) async => Right(testAccount));
      when(mockRepository.updateAccount(any)).thenAnswer(
          (_) async => Right(testAccount.copyWith(isActive: false)));

      // Act
      final result = await useCase(accountId: accountId);

      // Assert
      expect(result.isRight(), true);
      verify(mockRepository.getAccount(accountId));
      verify(mockRepository.updateAccount(
        argThat(
            predicate<AccountEntity>((account) => account.isActive == false)),
      ));
    });

    test('should return ValidationFailure when account is already inactive',
        () async {
      // Arrange
      when(mockRepository.getAccount(accountId)).thenAnswer(
          (_) async => Right(testAccount.copyWith(isActive: false)));

      // Act
      final result = await useCase(accountId: accountId);

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Should return failure'),
      );
      verifyNever(mockRepository.updateAccount(any));
    });

    test('should return failure when account not found', () async {
      // Arrange
      when(mockRepository.getAccount(accountId))
          .thenAnswer((_) async => const Left(DatabaseFailure('Not found')));

      // Act
      final result = await useCase(accountId: accountId);

      // Assert
      expect(result.isLeft(), true);
      verifyNever(mockRepository.updateAccount(any));
    });
  });
}
