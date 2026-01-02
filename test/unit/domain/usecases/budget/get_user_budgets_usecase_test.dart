import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';

import 'package:personal_finance/domain/usecases/budget/get_user_budgets_usecase.dart';

import 'create_budget_usecase_test.mocks.dart';

// Using the same mocks file as CreateBudgetUseCase for BudgetRepository

void main() {
  late GetUserBudgetsUseCase useCase;
  late MockBudgetRepository mockRepository;

  setUp(() {
    mockRepository = MockBudgetRepository();
    useCase = GetUserBudgetsUseCase(mockRepository);
  });

  group('GetUserBudgetsUseCase', () {
    const userId = 1;
    final testBudgets = [
      BudgetEntity(
        id: 1,
        userId: userId,
        categoryId: 1,
        amount: 1000,
        period: 'monthly',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      BudgetEntity(
        id: 2,
        userId: userId,
        categoryId: 2,
        amount: 500,
        period: 'weekly',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        isActive: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    test('should return all budgets', () async {
      when(mockRepository.getBudgetsByUser(userId))
          .thenAnswer((_) async => Right(testBudgets));

      final result = await useCase(userId: userId, activeOnly: false);

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not fail'),
        (r) => expect(r.length, 2),
      );
    });

    test('should return only active budgets', () async {
      when(mockRepository.getBudgetsByUser(userId))
          .thenAnswer((_) async => Right(testBudgets));

      final result = await useCase(userId: userId, activeOnly: true);

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not fail'),
        (r) => expect(r.length, 1),
      );
    });

    test('should filter by period', () async {
      when(mockRepository.getBudgetsByUser(userId))
          .thenAnswer((_) async => Right(testBudgets));

      final result =
          await useCase(userId: userId, period: 'weekly', activeOnly: false);

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not fail'),
        (r) => expect(r.first.period, 'weekly'),
      );
    });
  });
}
