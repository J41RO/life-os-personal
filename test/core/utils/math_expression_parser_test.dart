import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/utils/math_expression_parser.dart';

void main() {
  group('MathExpressionParser', () {
    test('should return null for invalid expressions', () {
      expect(MathExpressionParser.evaluate('abc'), null);
      expect(MathExpressionParser.evaluate(''), null);
      expect(MathExpressionParser.evaluate('12+'), null);
    });

    test('should evaluate simple addition', () {
      expect(MathExpressionParser.evaluate('10+20'), 30.0);
      expect(MathExpressionParser.evaluate('1.5+2.5'), 4.0);
    });

    test('should evaluate simple subtraction', () {
      expect(MathExpressionParser.evaluate('30-10'), 20.0);
    });

    test('should evaluate simple multiplication', () {
      expect(MathExpressionParser.evaluate('5*4'), 20.0);
    });

    test('should evaluate simple division', () {
      expect(MathExpressionParser.evaluate('20/4'), 5.0);
    });

    test('should evaluate mixed expressions with precedence', () {
      // 10 + 2 * 5 = 20 (multiplication first)
      expect(MathExpressionParser.evaluate('10+2*5'), 20.0);
      // (10 + 2) * 5 = 60 (parentheses) - simple parser might not support parens yet, but let's see.
      // For now, let's stick to basic left-to-right logic or simple precedence if easy.
      // Let's assume standard precedence: * / before + -
      expect(MathExpressionParser.evaluate('10+20/2'), 20.0);
    });

    test('should handle spaces', () {
      expect(MathExpressionParser.evaluate(' 10 + 20 '), 30.0);
    });

    test('should handle multiple operations', () {
      expect(MathExpressionParser.evaluate('10+10+10'), 30.0);
      expect(MathExpressionParser.evaluate('15+20+10'), 45.0);
    });
  });
}
