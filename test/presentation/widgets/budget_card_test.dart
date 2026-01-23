import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/domain/entities/budget_entity.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/presentation/widgets/budget_card.dart';
import 'package:personal_finance/core/utils/currency_formatter.dart';

void main() {
  // Entidad de Categoría Mock
  final tCategory = CategoryEntity(
    id: 1,
    userId: 1,
    name: 'Alimentación',
    icon: 'comida',
    color: '#FF5722',
    type: 'expense',
    isActive: true,
    createdAt: DateTime.now(), // Test doesn't care
    updatedAt: DateTime.now(),
  );

  testWidgets('BudgetCard shows rollover amount correctly when positive',
      (WidgetTester tester) async {
    // 1. Arrange: Crear Presupuesto con Remanente Positivo
    final tBudget = BudgetEntity(
      id: 1,
      userId: 1,
      categoryId: 1,
      amount: 1000.0,
      rolloverAmount: 200.0, // Sobraron 200
      spent: 500.0,
      month: 5,
      year: 2024,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      category: tCategory,
    );

    // 2. Act: Renderizar UI
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BudgetCard(budget: tBudget),
      ),
    ));

    // 3. Assert: Verificar textos
    // 3. Assert: Verificar textos
    final expectedTotal = CurrencyFormatter.format(1200);
    final expectedRollover = CurrencyFormatter.format(200);

    // "de $1,200.00"
    expect(find.textContaining(expectedTotal), findsOneWidget);

    // Buscar el desglose "(+200... Remanente)"
    expect(find.textContaining('(+'), findsOneWidget);

    // Rollover can appear in total (partial match) or explicitly.
    // robust check: verify expectedRollover appears at least once
    expect(find.textContaining(expectedRollover), findsAtLeastNWidgets(1));
    expect(find.textContaining('Remanente'), findsOneWidget);

    // Verificar color verde (difícil en widget test puro sin contexto exacto, pero verificamos existencia)
  });

  testWidgets('BudgetCard shows rollover amount correctly when negative',
      (WidgetTester tester) async {
    // 1. Arrange: Crear Presupuesto con Remanente Negativo (Deuda)
    final tBudget = BudgetEntity(
      id: 1,
      userId: 1,
      categoryId: 1,
      amount: 1000.0,
      rolloverAmount: -100.0, // Debe 100
      spent: 0.0,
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
    // Base 1000 - 100 = 900
    final expectedTotalNeg = CurrencyFormatter.format(900);
    // "Restante: 900" AND "de 900" -> 2 occurrences
    expect(find.textContaining(expectedTotalNeg), findsAtLeastNWidgets(2));

    // Desglose
    // (100.00 Remanente) -> Sin el más, y color rojo visualmente
    expect(find.textContaining('Remanente'), findsOneWidget);
    // Verificar que NO tenga el '+'
    expect(find.textContaining('(+'), findsNothing);
  });
}
