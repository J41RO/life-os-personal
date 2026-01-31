import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:life_os_finance/presentation/screens/home/home_screen.dart';
import 'package:life_os_finance/presentation/screens/home/dashboard_view.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_event.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_state.dart';
import 'package:life_os_finance/presentation/bloc/transactions/transaction_bloc.dart';
import 'package:life_os_finance/presentation/bloc/transactions/transaction_state.dart';
import 'package:life_os_finance/presentation/bloc/transactions/transaction_event.dart';
import 'package:life_os_finance/presentation/bloc/category/category_bloc.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_bloc.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_event.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_state.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:life_os_finance/injection_container.dart';
import 'package:life_os_finance/data/services/update_service.dart';

class MockDashboardBloc extends MockBloc<DashboardEvent, DashboardState>
    implements DashboardBloc {}

class MockTransactionBloc extends MockBloc<TransactionEvent, TransactionState>
    implements TransactionBloc {}

class MockCategoryBloc extends MockBloc<CategoryEvent, CategoryState>
    implements CategoryBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class MockNotificationBloc
    extends MockBloc<NotificationEvent, NotificationState>
    implements NotificationBloc {}

class MockUpdateService extends Mock implements UpdateService {}

void main() {
  late MockDashboardBloc mockDashboardBloc;
  late MockTransactionBloc mockTransactionBloc;
  late MockCategoryBloc mockCategoryBloc;
  late MockAuthBloc mockAuthBloc;
  late MockNotificationBloc mockNotificationBloc;
  late MockUpdateService mockUpdateService;

  Widget createWidgetUnderTest() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardBloc>.value(value: mockDashboardBloc),
        BlocProvider<TransactionBloc>.value(value: mockTransactionBloc),
        BlocProvider<CategoryBloc>.value(value: mockCategoryBloc),
        BlocProvider<AuthBloc>.value(value: mockAuthBloc),
        BlocProvider<NotificationBloc>.value(value: mockNotificationBloc),
      ],
      child: const MaterialApp(home: HomeScreen()),
    );
  }

  setUp(() async {
    await sl.reset();
    mockDashboardBloc = MockDashboardBloc();
    mockTransactionBloc = MockTransactionBloc();
    mockCategoryBloc = MockCategoryBloc();
    mockAuthBloc = MockAuthBloc();
    mockNotificationBloc = MockNotificationBloc();
    mockUpdateService = MockUpdateService();

    // Default states
    when(() => mockTransactionBloc.state).thenReturn(TransactionInitial());
    when(() => mockCategoryBloc.state).thenReturn(CategoryInitial());
    when(() => mockAuthBloc.state).thenReturn(Unauthenticated());
    when(() => mockNotificationBloc.state).thenReturn(NotificationInitial());
    when(
      () => mockUpdateService.checkForUpdates(),
    ).thenAnswer((_) async => null);

    sl.registerFactory<DashboardBloc>(() => mockDashboardBloc);
    sl.registerFactory<TransactionBloc>(() => mockTransactionBloc);
    sl.registerFactory<CategoryBloc>(() => mockCategoryBloc);
    sl.registerFactory<AuthBloc>(() => mockAuthBloc);
    sl.registerFactory<NotificationBloc>(() => mockNotificationBloc);
    sl.registerSingleton<UpdateService>(mockUpdateService);
  });

  testWidgets(
    'renders DashboardView by default and NavigationRail in Sidebar',
    (tester) async {
      // Arrange
      when(() => mockDashboardBloc.state).thenReturn(
        DashboardLoaded(
          summary: FinancialSummary(
            availableBalance: 2450.00,
            totalAssets: 125000.00,
            totalLiabilities: 15000.00,
            netWorth: 110000.00,
            accounts: const [],
          ),
          user: const UserProfile(
            id: '1',
            name: 'Jairo',
            email: 'jairo@example.com',
            currency: 'COP',
            privacyLevel: PrivacyLevel.private,
          ),
          recentTransactions: const [],
        ),
      );

      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.byType(DashboardView), findsOneWidget);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('LIFE OS'), findsWidgets);
    },
  );

  testWidgets('navigates to different views via NavigationRail', (
    tester,
  ) async {
    // Arrange
    when(() => mockDashboardBloc.state).thenReturn(
      DashboardLoaded(
        summary: FinancialSummary(
          availableBalance: 2450.00,
          totalAssets: 125000.00,
          totalLiabilities: 15000.00,
          netWorth: 110000.00,
          accounts: const [],
        ),
        user: const UserProfile(
          id: '1',
          name: 'Jairo',
          email: 'jairo@example.com',
          currency: 'COP',
          privacyLevel: PrivacyLevel.private,
        ),
        recentTransactions: const [],
      ),
    );

    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Tap on Flujos
    final flowsIcon = find.byIcon(Icons.swap_horiz);
    await tester.tap(flowsIcon);
    await tester.pumpAndSettle();

    expect(find.text('Movimientos'), findsWidgets);
    expect(find.byType(DashboardView), findsNothing);

    // Tap on Perfil
    final profileIcon = find.byIcon(Icons.person_outline);
    await tester.tap(profileIcon);
    await tester.pumpAndSettle();

    expect(find.text('Perfil'), findsWidgets);
  });
}
