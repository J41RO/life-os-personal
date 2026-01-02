import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/entities/transaction_entity.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/transaction/calculate_monthly_expenses_usecase.dart';

import 'calculate_monthly_expenses_usecase_test.mocks.dart';

@GenerateMocks([TransactionRepository])
void main() {
  late CalculateMonthlyExpensesUseCase useCase;
  late MockTransactionRepository mockRepo;

  setUp(() {
    mockRepo = MockTransactionRepository();
    useCase = CalculateMonthlyExpensesUseCase(mockRepo);
  });

  test('should calculate total expenses', () async {
    final t1 = TransactionEntity(
        id: 1,
        userId: 1,
        accountId: 1,
        categoryId: 1,
        type: 'expense',
        amount: 100,
        transactionDate: DateTime.now(),
        isRecurring: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now());
    final t2 = TransactionEntity(
        id: 2,
        userId: 1,
        accountId: 1,
        categoryId: 1,
        type: 'income',
        amount: 500,
        transactionDate: DateTime.now(),
        isRecurring: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now());

    when(mockRepo.getTransactionsByDateRange(any, any, any))
        .thenAnswer((_) async => Right([t1, t2]));

    final result = await useCase(userId: 1, year: 2025, month: 1);

    expect(result.isRight(), true);
    result.fold(
      (l) => fail('should not fail'),
      (total) => expect(total, 100.0),
    );
  });
}
