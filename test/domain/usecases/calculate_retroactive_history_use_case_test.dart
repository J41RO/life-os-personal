import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:life_os_finance/domain/repositories/i_budget_repository.dart';
import 'package:life_os_finance/domain/usecases/calculate_retroactive_history_use_case.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';

import 'calculate_retroactive_history_use_case_test.mocks.dart';

@GenerateMocks([IBudgetRepository])
void main() {
  late CalculateRetroactiveHistoryUseCase useCase;
  late MockIBudgetRepository mockBudgetRepository;

  setUp(() {
    mockBudgetRepository = MockIBudgetRepository();
    useCase = CalculateRetroactiveHistoryUseCase(mockBudgetRepository);
  });

  final tBudget = Budget(
    id: '1',
    userId: 'user1',
    categoryId: 'cat1',
    amountLimit: 1000,
    period: BudgetPeriod.monthly,
  );

  final tHistoricalPeriods = [
    BudgetPeriodHistory(
      id: 'p1',
      budgetId: '1',
      categoryId: 'cat1',
      userId: 'user1',
      periodStart: DateTime.now().subtract(const Duration(days: 30)),
      periodEnd: DateTime.now(),
      plannedLimit: 1000,
      actualSpent: 500,
      periodType: BudgetPeriod.monthly,
      isClosed: true,
    ),
  ];

  test('should call generateHistoricalPeriods on the repository', () async {
    // Arrange
    when(
      mockBudgetRepository.generateHistoricalPeriods(any),
    ).thenAnswer((_) async => Right(tHistoricalPeriods));

    // Act
    final result = await useCase(tBudget);

    // Assert
    expect(result, Right(tHistoricalPeriods));
    verify(mockBudgetRepository.generateHistoricalPeriods(tBudget.id));
    verifyNoMoreInteractions(mockBudgetRepository);
  });
}
