import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/presentation/widgets/budget_card.dart';

void main() {
  final tCategory = CategoryEntity(
    id: 1,
    userId: 1,
    name: 'Alimentación',
    icon: 'comida',
    color: '#FF5722',
    type: 'expense',
    isActive: true,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  testWidgets(
      'BudgetCard shows Comparison Chart with Green bar when under budget',
      (WidgetTester tester) async {
    // 1. Arrange: Under budget (1000 Total, 500 Spent)
    final tBudget = BudgetEntity(
      id: 1,
      userId: 1,
      categoryId: 1,
      amount: 1000.0,
      rolloverAmount: 0.0,
      spent: 500.0,
      month: 5,
      year: 2024,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      category: tCategory,
    );

    // 2. Act
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BudgetCard(budget: tBudget),
      ),
    ));

    // 3. Assert
    expect(find.textContaining('Diferencia'), findsOneWidget);

    // Look for the Chart Container.
    // Instead of finding Stack (which is ambiguous), let's find the specific bars.

    // Verify Base Budget Bar (Grey)
    final baseBarFinder = find.byWidgetPredicate((widget) {
      if (widget is Container && widget.decoration is BoxDecoration) {
        final decoration = widget.decoration as BoxDecoration;
        // Allow grey[200] or grey[800] depending on theme mock, usually defaults to light
        return decoration.color == Colors.grey[200];
      }
      return false;
    });
    expect(baseBarFinder, findsWidgets);

    // Verify Spent Bar (Green for under budget)
    final greenBarFinder = find.byWidgetPredicate((widget) {
      if (widget is Container && widget.decoration is BoxDecoration) {
        final decoration = widget.decoration as BoxDecoration;
        return decoration.color == Colors.green;
      }
      return false;
    });
    expect(greenBarFinder, findsOneWidget);
  });

  testWidgets('BudgetCard shows Red bar when over budget',
      (WidgetTester tester) async {
    // 1. Arrange: Over budget (1000 Total, 1200 Spent)
    final tBudget = BudgetEntity(
      id: 1,
      userId: 1,
      categoryId: 1,
      amount: 1000.0,
      rolloverAmount: 0.0,
      spent: 1200.0,
      month: 5,
      year: 2024,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      category: tCategory,
    );

    // 2. Act
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BudgetCard(budget: tBudget),
      ),
    ));

    // 3. Assert
    // Verify Red Bar exists
    final redBarFinder = find.byWidgetPredicate((widget) {
      if (widget is Container && widget.decoration is BoxDecoration) {
        final decoration = widget.decoration as BoxDecoration;
        return decoration.color == Colors.red;
      }
      return false;
    });
    expect(redBarFinder, findsOneWidget);
  });
}
