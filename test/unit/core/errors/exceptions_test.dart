import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/errors/exceptions.dart';

void main() {
  group('DatabaseException', () {
    test('should have correct message', () {
      const testMessage = 'Database error occurred';
      final exception = DatabaseException(testMessage);

      expect(exception.message, testMessage);
    });

    test('toString should return formatted string', () {
      const testMessage = 'Test error';
      final exception = DatabaseException(testMessage);

      expect(exception.toString(), 'DatabaseException: Test error');
    });
  });

  group('CacheException', () {
    test('should have correct message', () {
      const testMessage = 'Cache error occurred';
      final exception = CacheException(testMessage);

      expect(exception.message, testMessage);
    });

    test('toString should return formatted string', () {
      const testMessage = 'Cache error';
      final exception = CacheException(testMessage);

      expect(exception.toString(), 'CacheException: Cache error');
    });
  });

  group('ValidationException', () {
    test('should have correct message', () {
      const testMessage = 'Validation failed';
      final exception = ValidationException(testMessage);

      expect(exception.message, testMessage);
    });

    test('toString should return formatted string', () {
      const testMessage = 'Invalid input';
      final exception = ValidationException(testMessage);

      expect(exception.toString(), 'ValidationException: Invalid input');
    });
  });
}
