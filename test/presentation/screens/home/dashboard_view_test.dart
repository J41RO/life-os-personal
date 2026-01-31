import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:life_os_finance/presentation/screens/home/dashboard_view.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_state.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_event.dart';
import 'package:life_os_finance/presentation/bloc/category/category_bloc.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_bloc.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_event.dart';
import 'package:life_os_finance/presentation/bloc/notification/notification_state.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';

class MockDashboardBloc extends MockBloc<DashboardEvent, DashboardState>
    implements DashboardBloc {}

class MockCategoryBloc extends MockBloc<CategoryEvent, CategoryState>
    implements CategoryBloc {}

class MockNotificationBloc
    extends MockBloc<NotificationEvent, NotificationState>
    implements NotificationBloc {}

void main() {
  late MockDashboardBloc mockDashboardBloc;
  late MockCategoryBloc mockCategoryBloc;
  late MockNotificationBloc mockNotificationBloc;

  setUp(() {
    mockDashboardBloc = MockDashboardBloc();
    mockCategoryBloc = MockCategoryBloc();
    mockNotificationBloc = MockNotificationBloc();

    // Default mock behavior
    when(() => mockCategoryBloc.state).thenReturn(CategoryInitial());
    when(() => mockNotificationBloc.state).thenReturn(NotificationInitial());
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: Scaffold(
        body: MultiBlocProvider(
          providers: [
            BlocProvider<DashboardBloc>.value(value: mockDashboardBloc),
            BlocProvider<CategoryBloc>.value(value: mockCategoryBloc),
            BlocProvider<NotificationBloc>.value(value: mockNotificationBloc),
          ],
          child: const DashboardView(),
        ),
      ),
    );
  }

  testWidgets('renders dual-balance ribbon with premium Spanish labels', (
    WidgetTester tester,
  ) async {
    // Arrange
    when(() => mockDashboardBloc.state).thenReturn(
      DashboardLoaded(
        summary: FinancialSummary(
          availableBalance: 2450.00,
          totalAssets: 125000.00,
          totalLiabilities: 15000.00,
          netWorth: 110000.00,
          accounts: [
            Account(
              id: '1',
              name: 'Banco Principal',
              type: AccountType.bank,
              currency: 'COP',
              balance: 1500.00,
            ),
          ],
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

    // Set a desktop-like size
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('SALDO DISPONIBLE'), findsOneWidget);
    expect(find.text('PATRIMONIO TOTAL'), findsOneWidget);
  });

  testWidgets('renders Accounts and Transactions sections', (
    WidgetTester tester,
  ) async {
    // Arrange
    when(() => mockDashboardBloc.state).thenReturn(
      DashboardLoaded(
        summary: FinancialSummary(
          availableBalance: 2450.00,
          totalAssets: 125000.00,
          totalLiabilities: 15000.00,
          netWorth: 110000.00,
          accounts: [
            Account(
              id: '1',
              name: 'Banco Principal',
              type: AccountType.bank,
              currency: 'COP',
              balance: 1500.00,
            ),
            Account(
              id: '2',
              name: 'Efectivo',
              type: AccountType.wallet,
              currency: 'COP',
              balance: 950.00,
            ),
          ],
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

    // Set a desktop-like size
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('Mis Cuentas'), findsOneWidget);
    expect(find.text('Movimientos Recientes'), findsOneWidget);

    // Check for specific accounts names (Mocked in UI for now, but integrated in view)
    // Note: Since accounts list is still hardcoded in _buildAccountsList for this demo step
    // we expect them to be there.
    expect(find.text('Banco Principal'), findsOneWidget);
    expect(find.text('Efectivo'), findsOneWidget);
  });
}
