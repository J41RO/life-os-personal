import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/account_entity.dart';
import 'package:personal_finance/domain/repositories/account_repository.dart';
import 'package:personal_finance/domain/usecases/account/get_total_balance_usecase.dart';

import 'get_total_balance_usecase_test.mocks.dart';

@GenerateMocks([AccountRepository])
void main() {
  late GetTotalBalanceUseCase useCase;
  late MockAccountRepository mockRepository;

  setUp(() {
    mockRepository = MockAccountRepository();
    useCase = GetTotalBalanceUseCase(mockRepository);
  });

  group('GetTotalBalanceUseCase', () {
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
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    test('should calculate total balance correctly', () async {
      // Arrange
      when(mockRepository.getActiveAccounts(userId))
          .thenAnswer((_) async => Right(testAccounts));

      // Act
      final result = await useCase(userId: userId);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return total'),
        (total) => expect(total, 1500.0),
      );
    });

    test('should return 0 when no accounts exist', () async {
      // Arrange
      when(mockRepository.getActiveAccounts(userId))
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
  });
}
