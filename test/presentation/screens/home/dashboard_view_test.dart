import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/presentation/screens/home/dashboard_view.dart';

void main() {
  Widget createWidgetUnderTest() {
    return const MaterialApp(home: Scaffold(body: DashboardView()));
  }

  testWidgets('renders dual-balance ribbon with correct labels', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('SALDO DISPONIBLE'), findsOneWidget);
    expect(find.text('PATRIMONIO TOTAL'), findsOneWidget);
    // Placeholder values
    expect(find.text('\$2,450.00'), findsOneWidget);
    expect(find.text('\$125,000.00'), findsOneWidget);
  });

  testWidgets('renders quick action sections', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('Accesos Rápidos'), findsOneWidget);
    expect(find.text('Cuentas'), findsOneWidget);
    expect(find.text('Inversiones'), findsOneWidget);
    expect(find.text('Familia'), findsOneWidget);
    expect(find.text('Educación'), findsOneWidget);

    expect(find.byIcon(Icons.account_balance_wallet), findsOneWidget);
    expect(find.byIcon(Icons.trending_up), findsOneWidget);
    expect(find.byIcon(Icons.family_restroom), findsOneWidget);
    expect(find.byIcon(Icons.school), findsOneWidget);
  });
}
