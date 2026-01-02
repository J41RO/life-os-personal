import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/transaction/get_monthly_transactions_usecase.dart';

import 'get_monthly_transactions_usecase_test.mocks.dart';

@GenerateMocks([TransactionRepository])
void main() {
  late GetMonthlyTransactionsUseCase useCase;
  late MockTransactionRepository mockRepo;

  setUp(() {
    mockRepo = MockTransactionRepository();
    useCase = GetMonthlyTransactionsUseCase(mockRepo);
  });

  test('should return transactions for month', () async {
    when(mockRepo.getTransactionsByDateRange(any, any, any))
        .thenAnswer((_) async => const Right([]));

    final result = await useCase(userId: 1, year: 2025, month: 1);

    expect(result.isRight(), true);
    verify(mockRepo.getTransactionsByDateRange(1, any, any));
  });

  test('should fail when month is invalid', () async {
    final result = await useCase(
      userId: 1,
      year: 2025,
      month: 13,
    );
    expect(result.isLeft(), true);
  });
}
