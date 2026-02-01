import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:life_os_finance/domain/repositories/i_user_repository.dart';
import 'package:life_os_finance/domain/repositories/i_transaction_repository.dart';
import 'package:life_os_finance/domain/usecases/get_emergency_fund_status_use_case.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';

import 'get_emergency_fund_status_use_case_test.mocks.dart';

@GenerateMocks([IUserRepository, ITransactionRepository])
void main() {
  late GetEmergencyFundStatusUseCase useCase;
  late MockIUserRepository mockUserRepository;
  late MockITransactionRepository mockTransactionRepository;

  setUp(() {
    mockUserRepository = MockIUserRepository();
    mockTransactionRepository = MockITransactionRepository();
    useCase = GetEmergencyFundStatusUseCase(
      userRepository: mockUserRepository,
      transactionRepository: mockTransactionRepository,
    );
  });

  final tFinancialSummary = FinancialSummary(
    availableBalance: 3000.0, // Liquid Assets
    totalAssets: 5000.0,
    totalLiabilities: 0.0,
    netWorth: 5000.0,
    accounts: [],
  );

  // 1 month of expenses = 1000
  // 3 months = 3000 (avg = 1000)
  // Coverage = 3000 / 1000 = 3.0 months
  final tTransactions = [
    Transaction(
      id: '1',
      userId: 'u1',
      accountId: 'a1',
      amount: 1000.0,
      type: TransactionType.expense,
      date: DateTime.now().subtract(const Duration(days: 15)),
    ),
    Transaction(
      id: '2',
      userId: 'u1',
      accountId: 'a1',
      amount: 1000.0,
      type: TransactionType.expense,
      date: DateTime.now().subtract(const Duration(days: 45)),
    ),
    Transaction(
      id: '3',
      userId: 'u1',
      accountId: 'a1',
      amount: 1000.0,
      type: TransactionType.expense,
      date: DateTime.now().subtract(const Duration(days: 75)),
    ),
  ];

  test(
    'should calculate coverage months correctly based on 3-month average',
    () async {
      // Arrange
      when(
        mockUserRepository.getFinancialSummary(),
      ).thenAnswer((_) async => Right(tFinancialSummary));
      when(
        mockTransactionRepository.getTransactions(
          startDate: anyNamed('startDate'),
          endDate: anyNamed('endDate'),
        ),
      ).thenAnswer((_) async => Right(tTransactions));

      // Act
      final result = await useCase();

      // Assert
      expect(result.isRight(), true);
      result.fold((l) => fail('Should return Right'), (status) {
        expect(status.currentCoverageMonths, 3.0);
        expect(status.monthlyAverageSpent, 1000.0);
        expect(status.liquidAssets, 3000.0);
      });
    },
  );
}
