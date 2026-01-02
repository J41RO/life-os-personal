import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';
import 'package:personal_finance/domain/repositories/budget_repository.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/budget/get_budget_progress_usecase.dart';

import 'get_budget_progress_usecase_test.mocks.dart';

@GenerateMocks([BudgetRepository, TransactionRepository])
void main() {
  late GetBudgetProgressUseCase useCase;
  late MockBudgetRepository mockBudgetRepo;
  late MockTransactionRepository mockTransactionRepo;

  setUp(() {
    mockBudgetRepo = MockBudgetRepository();
    mockTransactionRepo = MockTransactionRepository();
    useCase = GetBudgetProgressUseCase(
      budgetRepository: mockBudgetRepo,
      transactionRepository: mockTransactionRepo,
    );
  });

  group('GetBudgetProgressUseCase', () {
    const budgetId = 1;
    final testBudget = BudgetEntity(
      id: budgetId,
      userId: 1,
      categoryId: 1,
      amount: 1000.0,
      period: 'monthly',
      startDate: DateTime(2025, 1, 1),
      endDate: DateTime(2025, 1, 31),
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should calculate progress correctly (OK status)', () async {
      when(mockBudgetRepo.getBudget(budgetId))
          .thenAnswer((_) async => Right(testBudget));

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
                  isRecurring: false,
                )
              ]));

      final result = await useCase(budgetId: budgetId);

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not fail'),
        (progress) {
          expect(progress.spent, 200.0);
          expect(progress.remaining, 800.0);
          expect(progress.percentageUsed, 20.0);
          expect(progress.status, BudgetStatus.ok);
        },
      );
    });

    test('should return Warning status when > 80%', () async {
      when(mockBudgetRepo.getBudget(budgetId))
          .thenAnswer((_) async => Right(testBudget));

      when(mockTransactionRepo.getTransactionsByCategory(1))
          .thenAnswer((_) async => Right([
                TransactionEntity(
                  id: 1,
                  userId: 1,
                  accountId: 1,
                  categoryId: 1,
                  type: 'expense',
                  amount: 850.0,
                  transactionDate: DateTime(2025, 1, 15),
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                  isRecurring: false,
                )
              ]));

      final result = await useCase(budgetId: budgetId);

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not fail'),
        (progress) {
          expect(progress.status, BudgetStatus.warning);
        },
      );
    });

    test('should return Exceeded status when > 100%', () async {
      when(mockBudgetRepo.getBudget(budgetId))
          .thenAnswer((_) async => Right(testBudget));

      when(mockTransactionRepo.getTransactionsByCategory(1))
          .thenAnswer((_) async => Right([
                TransactionEntity(
                  id: 1,
                  userId: 1,
                  accountId: 1,
                  categoryId: 1,
                  type: 'expense',
                  amount: 1100.0,
                  transactionDate: DateTime(2025, 1, 15),
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                  isRecurring: false,
                )
              ]));

      final result = await useCase(budgetId: budgetId);

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not fail'),
        (progress) {
          expect(progress.status, BudgetStatus.exceeded);
        },
      );
    });
  });
}
