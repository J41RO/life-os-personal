import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/repositories/budget_repository.dart';
import 'package:personal_finance/domain/usecases/budget/calculate_rollover_usecase.dart';

import 'calculate_rollover_usecase_test.mocks.dart';

@GenerateMocks([BudgetRepository])
void main() {
  late CalculateRolloverUseCase useCase;
  late MockBudgetRepository mockBudgetRepository;

  setUp(() {
    mockBudgetRepository = MockBudgetRepository();
    useCase = CalculateRolloverUseCase(mockBudgetRepository);
  });

  const tUserId = 1;
  const tCategoryId = 1;
  const tYear = 2024;
  const tMonth = 5; // Mayo

  // Presupuesto del mes anterior (Abril: mes 4)
  final tPrevBudget = BudgetEntity(
    id: 1,
    userId: tUserId,
    categoryId: tCategoryId,
    amount: 1000.0,
    spent: 800.0, // Sobraron 200
    rolloverAmount: 0.0,
    month: 4,
    year: tYear,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  test('should return remaining amount from previous month as rollover',
      () async {
    // Arrange
    when(mockBudgetRepository.getBudgetByCategory(
      userId: tUserId,
      categoryId: tCategoryId,
      month: 4, // Mes anterior
      year: tYear,
    )).thenAnswer((_) async => Right(tPrevBudget));

    // Act
    final result = await useCase(
      userId: tUserId,
      categoryId: tCategoryId,
      month: tMonth,
      year: tYear,
    );

    // Assert
    expect(result, const Right(200.0)); // 1000 - 800 = 200
    verify(mockBudgetRepository.getBudgetByCategory(
      userId: tUserId,
      categoryId: tCategoryId,
      month: 4,
      year: tYear,
    ));
    verifyNoMoreInteractions(mockBudgetRepository);
  });

  test('should return 0.0 if no previous budget exists', () async {
    // Arrange
    when(mockBudgetRepository.getBudgetByCategory(
      userId: tUserId,
      categoryId: tCategoryId,
      month: 4,
      year: tYear,
    )).thenAnswer((_) async => const Right(null));

    // Act
    final result = await useCase(
      userId: tUserId,
      categoryId: tCategoryId,
      month: tMonth,
      year: tYear,
    );

    // Assert
    expect(result, const Right(0.0));
  });

  test('should handle month rollover (January to December previous year)',
      () async {
    // Arrange
    const tJanMonth = 1;
    const tJanYear = 2024;
    // Previous is Dec 2023

    when(mockBudgetRepository.getBudgetByCategory(
      userId: tUserId,
      categoryId: tCategoryId,
      month: 12,
      year: 2023,
    )).thenAnswer((_) async => Right(tPrevBudget));

    // Act
    final result = await useCase(
      userId: tUserId,
      categoryId: tCategoryId,
      month: tJanMonth,
      year: tJanYear,
    );

    // Assert
    expect(result, const Right(200.0));
    verify(mockBudgetRepository.getBudgetByCategory(
      userId: tUserId,
      categoryId: tCategoryId,
      month: 12,
      year: 2023,
    ));
  });
}
