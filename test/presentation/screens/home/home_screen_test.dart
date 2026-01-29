import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/presentation/screens/home/home_screen.dart';
import 'package:life_os_finance/presentation/screens/home/dashboard_view.dart';

void main() {
  Widget createWidgetUnderTest() {
    return const MaterialApp(home: HomeScreen());
  }

  testWidgets('renders DashboardView by default', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(DashboardView), findsOneWidget);
    expect(find.text('LIFE OS FINANCE'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  testWidgets('navigates to different views via BottomNavigationBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    // Initially Dashboard
    expect(find.byType(DashboardView), findsOneWidget);

    // Tap on Flujos
    await tester.tap(find.byIcon(Icons.swap_horiz));
    await tester.pump();

    expect(find.text('Movimientos'), findsOneWidget);
    expect(find.byType(DashboardView), findsNothing);

    // Tap on Yo (Profile)
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();

    expect(find.text('Perfil'), findsOneWidget);
  });
}
