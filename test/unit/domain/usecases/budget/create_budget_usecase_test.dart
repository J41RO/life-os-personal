import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/repositories/budget_repository.dart';
import 'package:personal_finance/domain/usecases/budget/create_budget_usecase.dart';

import 'create_budget_usecase_test.mocks.dart';

@GenerateMocks([BudgetRepository])
void main() {
  late CreateBudgetUseCase useCase;
  late MockBudgetRepository mockRepository;

  setUp(() {
    mockRepository = MockBudgetRepository();
    useCase = CreateBudgetUseCase(mockRepository);
  });

  group('CreateBudgetUseCase', () {
    const userId = 1;
    const categoryId = 1;
    const amount = 1000000.0;
    const period = 'monthly';
    final startDate = DateTime(2025, 1, 1);
    final endDate = DateTime(2025, 1, 31);

    test('should create budget successfully', () async {
      when(mockRepository.createBudget(any))
          .thenAnswer((_) async => Right(BudgetEntity(
                id: 1,
                userId: userId,
                categoryId: categoryId,
                amount: amount,
                period: period,
                startDate: startDate,
                endDate: endDate,
                isActive: true,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              )));

      final result = await useCase(
        userId: userId,
        categoryId: categoryId,
        amount: amount,
        period: period,
        startDate: startDate,
        endDate: endDate,
      );

      expect(result.isRight(), true);
      verify(mockRepository.createBudget(any));
    });

    test('should return ValidationFailure when amount is negative', () async {
      final result = await useCase(
        userId: userId,
        categoryId: categoryId,
        amount: -100.0,
        period: period,
        startDate: startDate,
        endDate: endDate,
      );

      expect(result.isLeft(), true);
      verifyNever(mockRepository.createBudget(any));
    });

    test('should return ValidationFailure when period is invalid', () async {
      final result = await useCase(
        userId: userId,
        categoryId: categoryId,
        amount: amount,
        period: 'invalid',
        startDate: startDate,
        endDate: endDate,
      );

      expect(result.isLeft(), true);
    });

    test('should return ValidationFailure when end date is before start',
        () async {
      final result = await useCase(
        userId: userId,
        categoryId: categoryId,
        amount: amount,
        period: period,
        startDate: endDate,
        endDate: startDate,
      );

      expect(result.isLeft(), true);
    });
  });
}
