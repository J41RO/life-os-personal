import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/usecases/budget/calculate_budget_summary_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/create_or_update_budget_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/delete_budget_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/get_monthly_budgets_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/copy_budgets_from_previous_month_usecase.dart';
import 'package:personal_finance/presentation/bloc/budget/budget_bloc.dart';
import 'package:personal_finance/presentation/bloc/budget/budget_event.dart';
import 'package:personal_finance/presentation/bloc/budget/budget_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'budget_bloc_test.mocks.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

class MockCopyBudgetsFromPreviousMonthUseCase extends Mock
    implements CopyBudgetsFromPreviousMonthUseCase {}

@GenerateMocks([
  GetMonthlyBudgetsUseCase,
  CreateOrUpdateBudgetUseCase,
  DeleteBudgetUseCase,
  CalculateBudgetSummaryUseCase,
])
void main() {
  late BudgetBloc bloc;
  late MockGetMonthlyBudgetsUseCase mockGetMonthlyBudgets;
  late MockCreateOrUpdateBudgetUseCase mockCreateOrUpdateBudget;
  late MockDeleteBudgetUseCase mockDeleteBudget;
  late MockCalculateBudgetSummaryUseCase mockCalculateBudgetSummary;
  late MockCopyBudgetsFromPreviousMonthUseCase mockCopyBudgetsFromPreviousMonth;
  late MockSharedPreferences mockSharedPreferences;

  setUp(() {
    mockGetMonthlyBudgets = MockGetMonthlyBudgetsUseCase();
    mockCreateOrUpdateBudget = MockCreateOrUpdateBudgetUseCase();
    mockDeleteBudget = MockDeleteBudgetUseCase();
    mockCalculateBudgetSummary = MockCalculateBudgetSummaryUseCase();
    mockCopyBudgetsFromPreviousMonth =
        MockCopyBudgetsFromPreviousMonthUseCase();
    mockSharedPreferences = MockSharedPreferences();

    bloc = BudgetBloc(
      getMonthlyBudgets: mockGetMonthlyBudgets,
      createOrUpdateBudget: mockCreateOrUpdateBudget,
      deleteBudget: mockDeleteBudget,
      calculateBudgetSummary: mockCalculateBudgetSummary,
      copyBudgetsFromPreviousMonth: mockCopyBudgetsFromPreviousMonth,
      sharedPreferences: mockSharedPreferences,
    );
  });

  tearDown(() {
    bloc.close();
  });

  const tUserId = 1;
  const tYear = 2024;
  const tMonth = 1;
  const tAmount = 1000.0;
  final tBudget = BudgetEntity(
    id: 1,
    userId: tUserId,
    categoryId: 1,
    amount: tAmount,
    month: tMonth,
    year: tYear,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  test('initial state should be BudgetInitial', () {
    expect(bloc.state, BudgetInitial());
  });

  group('GetMonthlyBudgetsEvent', () {
    blocTest<BudgetBloc, BudgetState>(
      'should emit [BudgetLoading, BudgetLoaded] when data is fetched successfully',
      build: () {
        when(mockGetMonthlyBudgets(
          userId: anyNamed('userId'),
          year: anyNamed('year'),
          month: anyNamed('month'),
        )).thenAnswer((_) async => Right([tBudget]));

        when(mockCalculateBudgetSummary(
          userId: anyNamed('userId'),
          year: anyNamed('year'),
          month: anyNamed('month'),
        )).thenAnswer((_) async => const Right({
              'totalBudgeted': 1000.0,
              'totalSpent': 500.0,
            }));

        return bloc;
      },
      act: (bloc) => bloc.add(const GetMonthlyBudgetsEvent(
        userId: tUserId,
        year: tYear,
        month: tMonth,
      )),
      expect: () => [
        BudgetLoading(),
        isA<BudgetLoaded>()
            .having((s) => s.budgets.length, 'budgets length', 1)
            .having((s) => s.totalBudgeted, 'totalBudgeted', 1000.0)
            .having((s) => s.totalSpent, 'totalSpent', 500.0),
      ],
    );

    blocTest<BudgetBloc, BudgetState>(
      'should emit [BudgetLoading, BudgetError] when fetching budgets fails',
      build: () {
        when(mockGetMonthlyBudgets(
          userId: anyNamed('userId'),
          year: anyNamed('year'),
          month: anyNamed('month'),
        )).thenAnswer(
            (_) async => const Left(DatabaseFailure('Error fetching budgets')));
        return bloc;
      },
      act: (bloc) => bloc.add(const GetMonthlyBudgetsEvent(
        userId: tUserId,
        year: tYear,
        month: tMonth,
      )),
      expect: () => [
        BudgetLoading(),
        const BudgetError('Error fetching budgets'),
      ],
    );
  });

  group('CreateOrUpdateBudgetEvent', () {
    blocTest<BudgetBloc, BudgetState>(
      'should emit [BudgetLoading, BudgetActionSuccess] when budget is saved',
      build: () {
        when(mockCreateOrUpdateBudget(
          userId: anyNamed('userId'),
          categoryId: anyNamed('categoryId'),
          amount: anyNamed('amount'),
          month: anyNamed('month'),
          year: anyNamed('year'),
        )).thenAnswer((_) async => Right(tBudget));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateOrUpdateBudgetEvent(
        userId: tUserId,
        categoryId: 1,
        amount: 500.0,
        month: tMonth,
        year: tYear,
      )),
      expect: () => [
        BudgetLoading(),
        const BudgetActionSuccess('Presupuesto guardado exitosamente'),
      ],
    );

    blocTest<BudgetBloc, BudgetState>(
      'should emit [BudgetLoading, BudgetError] when saving fails',
      build: () {
        when(mockCreateOrUpdateBudget(
          userId: anyNamed('userId'),
          categoryId: anyNamed('categoryId'),
          amount: anyNamed('amount'),
          month: anyNamed('month'),
          year: anyNamed('year'),
        )).thenAnswer(
            (_) async => const Left(DatabaseFailure('Error saving budget')));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateOrUpdateBudgetEvent(
        userId: tUserId,
        categoryId: 1,
        amount: 500.0,
        month: tMonth,
        year: tYear,
      )),
      expect: () => [
        BudgetLoading(),
        const BudgetError('Error saving budget'),
      ],
    );
  });

  group('DeleteBudgetEvent', () {
    blocTest<BudgetBloc, BudgetState>(
      'should emit [BudgetLoading, BudgetActionSuccess] when budget is deleted',
      build: () {
        when(mockDeleteBudget(any)).thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteBudgetEvent(1)),
      expect: () => [
        BudgetLoading(),
        const BudgetActionSuccess('Presupuesto eliminado exitosamente'),
      ],
    );
  });
}
