import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/domain/repositories/transaction_repository.dart';
import 'package:personal_finance/domain/usecases/transaction/get_transactions_by_account_usecase.dart';

import 'get_transactions_by_account_usecase_test.mocks.dart';

@GenerateMocks([TransactionRepository])
void main() {
  late GetTransactionsByAccountUseCase useCase;
  late MockTransactionRepository mockRepo;

  setUp(() {
    mockRepo = MockTransactionRepository();
    useCase = GetTransactionsByAccountUseCase(mockRepo);
  });

  test('should get transactions by account', () async {
    when(mockRepo.getTransactionsByAccount(any))
        .thenAnswer((_) async => const Right([]));

    final result = await useCase(accountId: 1);

    expect(result.isRight(), true);
    verify(mockRepo.getTransactionsByAccount(1));
  });
}
