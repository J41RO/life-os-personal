import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';

void main() {
  group('UserEntity', () {
    final testDate = DateTime(2025, 1, 1);
    final birthDate = DateTime(1990, 6, 15);

    test('should create entity with all properties', () {
      final entity = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: birthDate,
        country: 'Colombia',
        currency: 'COP',
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.id, 1);
      expect(entity.fullName, 'John Doe');
      expect(entity.birthDate, birthDate);
      expect(entity.country, 'Colombia');
      expect(entity.currency, 'COP');
      expect(entity.createdAt, testDate);
      expect(entity.updatedAt, testDate);
    });

    test('should calculate age correctly', () {
      final entity = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: DateTime(1990, 1, 1),
        country: 'Colombia',
        currency: 'COP',
        createdAt: testDate,
        updatedAt: testDate,
      );

      // En 2025, alguien nacido en 1990 tiene 35 años
      expect(entity.age, greaterThanOrEqualTo(34));
    });

    test('should support copyWith', () {
      final entity = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: birthDate,
        country: 'Colombia',
        currency: 'COP',
        createdAt: testDate,
        updatedAt: testDate,
      );

      final copied = entity.copyWith(fullName: 'Jane Doe', country: 'USA');

      expect(copied.id, entity.id);
      expect(copied.fullName, 'Jane Doe');
      expect(copied.country, 'USA');
      expect(copied.birthDate, entity.birthDate);
    });

    test('should implement Equatable correctly', () {
      final entity1 = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: birthDate,
        country: 'Colombia',
        currency: 'COP',
        createdAt: testDate,
        updatedAt: testDate,
      );

      final entity2 = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: birthDate,
        country: 'Colombia',
        currency: 'COP',
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity1, entity2);
      expect(entity1.hashCode, entity2.hashCode);
    });

    test('should have toString', () {
      final entity = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: birthDate,
        country: 'Colombia',
        currency: 'COP',
        createdAt: testDate,
        updatedAt: testDate,
      );

      expect(entity.toString(), contains('UserEntity'));
      expect(entity.toString(), contains('John Doe'));
    });
  });
}
