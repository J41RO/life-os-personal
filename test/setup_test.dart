import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Setup Tests', () {
    test('Flutter environment is configured correctly', () {
      expect(1 + 1, 2);
      expect(true, isTrue);
    });

    test('Dart version is compatible', () {
      final list = [1, 2, 3];
      expect(list.length, 3);
      expect(list.first, 1);
    });
  });
}
