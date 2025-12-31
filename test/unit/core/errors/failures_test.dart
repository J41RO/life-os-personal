import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/errors/failures.dart';

void main() {
  group('Failure', () {
    test('DatabaseFailure should extend Failure', () {
      const failure = DatabaseFailure('Test error');

      expect(failure, isA<Failure>());
      expect(failure.message, 'Test error');
    });

    test('CacheFailure should extend Failure', () {
      const failure = CacheFailure('Cache error');

      expect(failure, isA<Failure>());
      expect(failure.message, 'Cache error');
    });

    test('ValidationFailure should extend Failure', () {
      const failure = ValidationFailure('Validation error');

      expect(failure, isA<Failure>());
      expect(failure.message, 'Validation error');
    });
  });

  group('Equatable', () {
    test('two Failures with same message should be equal', () {
      const failure1 = DatabaseFailure('Error');
      const failure2 = DatabaseFailure('Error');

      expect(failure1, failure2);
      expect(failure1.hashCode, failure2.hashCode);
    });

    test('two Failures with different messages should not be equal', () {
      const failure1 = DatabaseFailure('Error 1');
      const failure2 = DatabaseFailure('Error 2');

      expect(failure1, isNot(failure2));
    });

    test('different Failure types should not be equal', () {
      const failure1 = DatabaseFailure('Error');
      const failure2 = CacheFailure('Error');

      expect(failure1, isNot(failure2));
    });

    test('props should return message', () {
      const failure = DatabaseFailure('Test');

      expect(failure.props, ['Test']);
    });
  });
}
