import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/transaction/get_transactions_by_category_usecase.dart';

import 'get_transactions_by_category_usecase_test.mocks.dart';

@GenerateMocks([TransactionRepository])
void main() {
  late GetTransactionsByCategoryUseCase useCase;
  late MockTransactionRepository mockRepo;

  setUp(() {
    mockRepo = MockTransactionRepository();
    useCase = GetTransactionsByCategoryUseCase(mockRepo);
  });

  test('should get transactions by category', () async {
    when(mockRepo.getTransactionsByCategory(any))
        .thenAnswer((_) async => const Right([]));

    final result = await useCase(categoryId: 1);

    expect(result.isRight(), true);
    verify(mockRepo.getTransactionsByCategory(1));
  });
}
