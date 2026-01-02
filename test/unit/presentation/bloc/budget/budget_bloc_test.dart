import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/usecases/budget/create_budget_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/get_user_budgets_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/get_budget_progress_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/check_budget_alert_usecase.dart';
import 'package:personal_finance/domain/usecases/budget/deactivate_budget_usecase.dart';
import 'package:personal_finance/presentation/bloc/budget/budget_bloc.dart';
import 'package:personal_finance/presentation/bloc/budget/budget_event.dart';
import 'package:personal_finance/presentation/bloc/budget/budget_state.dart';

import 'budget_bloc_test.mocks.dart';

@GenerateMocks([
  CreateBudgetUseCase,
  GetUserBudgetsUseCase,
  GetBudgetProgressUseCase,
  CheckBudgetAlertUseCase,
  DeactivateBudgetUseCase,
])
void main() {
  late BudgetBloc bloc;
  late MockCreateBudgetUseCase mockCreateBudget;
  late MockGetUserBudgetsUseCase mockGetUserBudgets;
  late MockGetBudgetProgressUseCase mockGetBudgetProgress;
  late MockCheckBudgetAlertUseCase mockCheckBudgetAlerts;
  late MockDeactivateBudgetUseCase mockDeactivateBudget;

  setUp(() {
    mockCreateBudget = MockCreateBudgetUseCase();
    mockGetUserBudgets = MockGetUserBudgetsUseCase();
    mockGetBudgetProgress = MockGetBudgetProgressUseCase();
    mockCheckBudgetAlerts = MockCheckBudgetAlertUseCase();
    mockDeactivateBudget = MockDeactivateBudgetUseCase();

    bloc = BudgetBloc(
      createBudget: mockCreateBudget,
      getUserBudgets: mockGetUserBudgets,
      getBudgetProgress: mockGetBudgetProgress,
      checkBudgetAlerts: mockCheckBudgetAlerts,
      deactivateBudget: mockDeactivateBudget,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('BudgetBloc', () {
    final testBudget = BudgetEntity(
      id: 1,
      userId: 1,
      categoryId: 1,
      amount: 1000000.0,
      period: 'monthly',
      startDate: DateTime(2025, 1, 1),
      endDate: DateTime(2025, 1, 31),
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('initial state should be BudgetInitial', () {
      expect(bloc.state, const BudgetInitial());
    });

    group('CreateBudgetEvent', () {
      blocTest<BudgetBloc, BudgetState>(
        'should emit [BudgetLoading, BudgetCreated] on success',
        build: () {
          when(mockCreateBudget.call(
            userId: anyNamed('userId'),
            categoryId: anyNamed('categoryId'),
            amount: anyNamed('amount'),
            period: anyNamed('period'),
            startDate: anyNamed('startDate'),
            endDate: anyNamed('endDate'),
          )).thenAnswer((_) async => Right(testBudget));
          return bloc;
        },
        act: (bloc) => bloc.add(CreateBudgetEvent(
          userId: 1,
          categoryId: 1,
          amount: 1000000.0,
          period: 'monthly',
          startDate: DateTime(2025, 1, 1),
          endDate: DateTime(2025, 1, 31),
        )),
        expect: () => [
          const BudgetLoading(),
          BudgetCreated(testBudget),
        ],
      );

      blocTest<BudgetBloc, BudgetState>(
        'should emit [BudgetLoading, BudgetError] on failure',
        build: () {
          when(mockCreateBudget.call(
            userId: anyNamed('userId'),
            categoryId: anyNamed('categoryId'),
            amount: anyNamed('amount'),
            period: anyNamed('period'),
            startDate: anyNamed('startDate'),
            endDate: anyNamed('endDate'),
          )).thenAnswer((_) async => const Left(ValidationFailure('Error')));
          return bloc;
        },
        act: (bloc) => bloc.add(CreateBudgetEvent(
          userId: 1,
          categoryId: 1,
          amount: 1000000.0,
          period: 'monthly',
          startDate: DateTime(2025, 1, 1),
          endDate: DateTime(2025, 1, 31),
        )),
        expect: () => [
          const BudgetLoading(),
          const BudgetError('Error'),
        ],
      );
    });

    group('GetUserBudgetsEvent', () {
      blocTest<BudgetBloc, BudgetState>(
        'should emit [BudgetLoading, BudgetsLoaded] on success',
        build: () {
          when(mockGetUserBudgets.call(
            userId: anyNamed('userId'),
            period: anyNamed('period'),
            activeOnly: anyNamed('activeOnly'),
          )).thenAnswer((_) async => Right([testBudget]));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetUserBudgetsEvent(userId: 1)),
        expect: () => [
          const BudgetLoading(),
          BudgetsLoaded([testBudget]),
        ],
      );

      blocTest<BudgetBloc, BudgetState>(
        'should emit [BudgetLoading, BudgetsEmpty] when no budgets',
        build: () {
          when(mockGetUserBudgets.call(
            userId: anyNamed('userId'),
            period: anyNamed('period'),
            activeOnly: anyNamed('activeOnly'),
          )).thenAnswer((_) async => const Right([]));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetUserBudgetsEvent(userId: 1)),
        expect: () => [
          const BudgetLoading(),
          const BudgetsEmpty(),
        ],
      );
    });

    group('GetBudgetProgressEvent', () {
      final testProgress = BudgetProgress(
        budget: testBudget,
        spent: 500000.0,
        remaining: 500000.0,
        percentageUsed: 50.0,
        status: BudgetStatus.ok,
      );

      blocTest<BudgetBloc, BudgetState>(
        'should emit [BudgetLoading, BudgetProgressLoaded] on success',
        build: () {
          when(mockGetBudgetProgress.call(budgetId: anyNamed('budgetId')))
              .thenAnswer((_) async => Right(testProgress));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetBudgetProgressEvent(1)),
        expect: () => [
          const BudgetLoading(),
          BudgetProgressLoaded(testProgress),
        ],
      );
    });

    group('CheckBudgetAlertsEvent', () {
      blocTest<BudgetBloc, BudgetState>(
        'should emit [BudgetLoading, BudgetAlertsLoaded] on success',
        build: () {
          when(mockCheckBudgetAlerts.call(userId: anyNamed('userId')))
              .thenAnswer((_) async => const Right([]));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckBudgetAlertsEvent(1)),
        expect: () => [
          const BudgetLoading(),
          const BudgetAlertsLoaded([]),
        ],
      );
    });

    group('DeactivateBudgetEvent', () {
      blocTest<BudgetBloc, BudgetState>(
        'should emit [BudgetLoading, BudgetDeactivated] on success',
        build: () {
          when(mockDeactivateBudget.call(budgetId: anyNamed('budgetId')))
              .thenAnswer((_) async => Right(testBudget));
          return bloc;
        },
        act: (bloc) => bloc.add(const DeactivateBudgetEvent(1)),
        expect: () => [
          const BudgetLoading(),
          BudgetDeactivated(testBudget),
        ],
      );
    });
  });
}
