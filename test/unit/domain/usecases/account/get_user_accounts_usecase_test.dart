import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/usecases/account/get_user_accounts_usecase.dart';

import 'get_user_accounts_usecase_test.mocks.dart';

@GenerateMocks([AccountRepository])
void main() {
  late GetUserAccountsUseCase useCase;
  late MockAccountRepository mockRepository;

  setUp(() {
    mockRepository = MockAccountRepository();
    useCase = GetUserAccountsUseCase(mockRepository);
  });

  group('GetUserAccountsUseCase', () {
    const userId = 1;

    final testAccounts = [
      AccountEntity(
        id: 1,
        userId: userId,
        name: 'Account 1',
        type: 'bank',
        balance: 1000.0,
        initialBalance: 1000.0,
        currency: 'COP',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      AccountEntity(
        id: 2,
        userId: userId,
        name: 'Account 2',
        type: 'cash',
        balance: 500.0,
        initialBalance: 500.0,
        currency: 'COP',
        isActive: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    test('should get all accounts when activeOnly is false', () async {
      // Arrange
      when(mockRepository.getAccountsByUser(userId))
          .thenAnswer((_) async => Right(testAccounts));

      // Act
      final result = await useCase(userId: userId, activeOnly: false);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return accounts'),
        (accounts) => expect(accounts.length, 2),
      );
      verify(mockRepository.getAccountsByUser(userId));
    });

    test('should get only active accounts when activeOnly is true', () async {
      // Arrange
      when(mockRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => Right([testAccounts[0]]));

      // Act
      final result = await useCase(userId: userId, activeOnly: true);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return accounts'),
        (accounts) {
          expect(accounts.length, 1);
          expect(accounts.first.isActive, true);
        },
      );
      verify(mockRepository.getActiveAccounts(userId));
    });
  });
}
