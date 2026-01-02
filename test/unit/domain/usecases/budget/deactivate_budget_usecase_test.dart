import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';

import 'package:personal_finance/domain/usecases/budget/deactivate_budget_usecase.dart';

import 'create_budget_usecase_test.mocks.dart';

void main() {
  late DeactivateBudgetUseCase useCase;
  late MockBudgetRepository mockRepository;

  setUp(() {
    mockRepository = MockBudgetRepository();
    useCase = DeactivateBudgetUseCase(mockRepository);
  });

  group('DeactivateBudgetUseCase', () {
    const budgetId = 1;
    final testBudget = BudgetEntity(
      id: budgetId,
      userId: 1,
      categoryId: 1,
      amount: 1000.0,
      period: 'monthly',
      startDate: DateTime.now(),
      endDate: DateTime.now(),
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should deactivate budget successfully', () async {
      when(mockRepository.getBudget(budgetId))
          .thenAnswer((_) async => Right(testBudget));
      when(mockRepository.updateBudget(any))
          .thenAnswer((_) async => Right(testBudget.copyWith(isActive: false)));

      final result = await useCase(budgetId: budgetId);

      expect(result.isRight(), true);
      verify(mockRepository.updateBudget(any));
    });

    test('should fail if already inactive', () async {
      when(mockRepository.getBudget(budgetId))
          .thenAnswer((_) async => Right(testBudget.copyWith(isActive: false)));

      final result = await useCase(budgetId: budgetId);

      expect(result.isLeft(), true);
      verifyNever(mockRepository.updateBudget(any));
    });
  });
}
