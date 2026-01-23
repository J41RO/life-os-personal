class MathExpressionParser {
  static double? evaluate(String expression) {
    try {
      if (expression.trim().isEmpty) return null;

      // Normalize: remove spaces
      final cleanExpr = expression.replaceAll(' ', '');

      // Basic validation: must verify allowed chars only (digits, ., +, -, *, /)
      if (!RegExp(r'^[0-9\.\+\-\*\/]+$').hasMatch(cleanExpr)) return null;

      // Tokenize? simplistic approach
      // Let's use a simple recursive descent or dual-pass logic.
      // We need to handle: 10+2*5 -> 20.

      // Step 1: Split into terms separated by + or - (and keep delimiters)
      // Actually simpler:
      // 1. Break down into list of numbers and operators.

      final tokens = _tokenize(cleanExpr);
      if (tokens.isEmpty) return null;

      // Step 2: Process * and /
      final intermediate = _processHighPrecedence(tokens);

      // Step 3: Process + and -
      final result = _processLowPrecedence(intermediate);

      return result;
    } catch (e) {
      return null;
    }
  }

  static List<String> _tokenize(String expr) {
    final tokens = <String>[];
    final buffer = StringBuffer();

    for (int i = 0; i < expr.length; i++) {
      final char = expr[i];
      if ('+-*/'.contains(char)) {
        if (buffer.isNotEmpty) {
          tokens.add(buffer.toString());
          buffer.clear();
        }
        tokens.add(char);
      } else {
        buffer.write(char);
      }
    }
    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    }
    return tokens;
  }

  static List<String> _processHighPrecedence(List<String> tokens) {
    final newTokens = <String>[];

    for (int i = 0; i < tokens.length; i++) {
      final token = tokens[i];

      if (token == '*' || token == '/') {
        // Pop previous operand
        final prev = double.parse(newTokens.removeLast());
        // Get next operand
        final next = double.parse(tokens[++i]);

        final res = token == '*' ? prev * next : prev / next;
        newTokens.add(res.toString());
      } else {
        newTokens.add(token);
      }
    }
    return newTokens;
  }

  static double _processLowPrecedence(List<String> tokens) {
    double result = double.parse(tokens[0]);

    for (int i = 1; i < tokens.length; i += 2) {
      final op = tokens[i];
      final next = double.parse(tokens[i + 1]);

      if (op == '+') {
        result += next;
      } else if (op == '-') {
        result -= next;
      }
    }
    return result;
  }
}
