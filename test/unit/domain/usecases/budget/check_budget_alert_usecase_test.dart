import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';

import 'package:personal_finance/domain/usecases/budget/check_budget_alert_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/get_budget_progress_usecase.dart';

import 'get_budget_progress_usecase_test.mocks.dart';

// Reusing mocks from get_budget_progress_usecase_test since it has both
void main() {
  late CheckBudgetAlertUseCase useCase;
  late MockBudgetRepository mockBudgetRepo;
  late MockTransactionRepository mockTransactionRepo;

  setUp(() {
    mockBudgetRepo = MockBudgetRepository();
    mockTransactionRepo = MockTransactionRepository();
    useCase = CheckBudgetAlertUseCase(
      budgetRepository: mockBudgetRepo,
      transactionRepository: mockTransactionRepo,
    );
  });

  group('CheckBudgetAlertUseCase', () {
    const userId = 1;
    final budget1 = BudgetEntity(
      id: 1,
      userId: userId,
      categoryId: 1,
      amount: 1000.0,
      period: 'monthly',
      startDate: DateTime(2025, 1, 1),
      endDate: DateTime(2025, 1, 31),
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ); // Will calculate to OK

    final budget2 = BudgetEntity(
      id: 2,
      userId: userId,
      categoryId: 2,
      amount: 500.0,
      period: 'monthly',
      startDate: DateTime(2025, 1, 1),
      endDate: DateTime(2025, 1, 31),
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ); // Will calculate to WARNING

    test('should return alerts for warning/exceeded budgets', () async {
      when(mockBudgetRepo.getBudgetsByUser(userId))
          .thenAnswer((_) async => Right([budget1, budget2]));

      // Mocking for Budget 1 (OK - 200 spent / 1000)
      when(mockBudgetRepo.getBudget(1)).thenAnswer((_) async => Right(budget1));
      when(mockTransactionRepo.getTransactionsByCategory(1))
          .thenAnswer((_) async => Right([
                TransactionEntity(
                    id: 1,
                    userId: 1,
                    accountId: 1,
                    categoryId: 1,
                    type: 'expense',
                    amount: 200.0,
                    transactionDate: DateTime(2025, 1, 15),
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    isRecurring: false)
              ]));

      // Mocking for Budget 2 (WARNING - 450 spent / 500 = 90%)
      when(mockBudgetRepo.getBudget(2)).thenAnswer((_) async => Right(budget2));
      when(mockTransactionRepo.getTransactionsByCategory(2))
          .thenAnswer((_) async => Right([
                TransactionEntity(
                    id: 2,
                    userId: 1,
                    accountId: 1,
                    categoryId: 2,
                    type: 'expense',
                    amount: 450.0,
                    transactionDate: DateTime(2025, 1, 15),
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    isRecurring: false)
              ]));

      final result = await useCase(userId: userId);

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not fail'),
        (alerts) {
          expect(alerts.length, 1);
          expect(alerts.first.budgetId, 2);
          expect(alerts.first.status, BudgetStatus.warning);
        },
      );
    });
  });
}
