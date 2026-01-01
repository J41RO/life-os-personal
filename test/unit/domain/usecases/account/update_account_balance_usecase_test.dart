import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/usecases/account/update_account_balance_usecase.dart';

import 'update_account_balance_usecase_test.mocks.dart';

@GenerateMocks([AccountRepository])
void main() {
  late UpdateAccountBalanceUseCase useCase;
  late MockAccountRepository mockRepository;

  setUp(() {
    mockRepository = MockAccountRepository();
    useCase = UpdateAccountBalanceUseCase(mockRepository);
  });

  group('UpdateAccountBalanceUseCase', () {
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

    test('should update balance successfully', () async {
      // Arrange
      const newBalance = 1500.0;
      when(mockRepository.updateBalance(accountId, newBalance)).thenAnswer(
          (_) async => Right(testAccount.copyWith(balance: newBalance)));

      // Act
      final result = await useCase(
        accountId: accountId,
        newBalance: newBalance,
      );

      // Assert
      expect(result.isRight(), true);
      verify(mockRepository.updateBalance(accountId, newBalance));
    });
  });
}
