import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/presentation/widgets/numeric_keypad.dart';

void main() {
  group('NumericKeypad Widget Tests', () {
    testWidgets('should render all digits from 0 to 9', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NumericKeypad(onDigitPressed: (_) {}, onDeletePressed: () {}),
          ),
        ),
      );

      for (int i = 0; i <= 9; i++) {
        expect(find.text('$i'), findsOneWidget);
      }
    });

    testWidgets('should call onDigitPressed when a digit is tapped', (
      WidgetTester tester,
    ) async {
      String pressedDigit = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NumericKeypad(
              onDigitPressed: (digit) => pressedDigit = digit,
              onDeletePressed: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('5'));
      expect(pressedDigit, '5');
    });

    testWidgets('should call onDeletePressed when delete button is tapped', (
      WidgetTester tester,
    ) async {
      bool deletePressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NumericKeypad(
              onDigitPressed: (_) {},
              onDeletePressed: () => deletePressed = true,
            ),
          ),
        ),
      );

      // Assuming delete button has an icon or specific text. Let's look for backspace icon.
      final deleteBtn = find.byIcon(Icons.backspace_outlined);
      await tester.tap(deleteBtn);
      expect(deletePressed, true);
    });
    group('NumericKeypad Digits Selection', () {
      // Requirements: selection for 4 or 6 digits.
      // This might be better handled in the parent widget, but let's see if we want UI for it here.
      // Based on user feedback, a button for 4 or 6 digits.
    });
  });
}
