import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/data/models/user_model.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';

void main() {
  group('UserModel', () {
    final testMap = {
      'id': 1,
      'full_name': 'John Doe',
      'birth_date': '1990-06-15',
      'country': 'Colombia',
      'currency': 'COP',
      'created_at': '2025-01-01T00:00:00.000',
      'updated_at': '2025-01-01T00:00:00.000',
    };

    test('should create model from map', () {
      final model = UserModel.fromMap(testMap);

      expect(model.id, 1);
      expect(model.fullName, 'John Doe');
      expect(model.birthDate, '1990-06-15');
      expect(model.country, 'Colombia');
      expect(model.currency, 'COP');
    });

    test('should convert model to map', () {
      const model = UserModel(
        id: 1,
        fullName: 'John Doe',
        birthDate: '1990-06-15',
        country: 'Colombia',
        currency: 'COP',
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map['id'], 1);
      expect(map['full_name'], 'John Doe');
      expect(map['birth_date'], '1990-06-15');
      expect(map['country'], 'Colombia');
    });

    test('should convert model to map without id when id is null', () {
      const model = UserModel(
        fullName: 'John Doe',
        birthDate: '1990-06-15',
        country: 'Colombia',
        currency: 'COP',
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final map = model.toMap();

      expect(map.containsKey('id'), false);
      expect(map['full_name'], 'John Doe');
    });

    test('should convert entity to model', () {
      final entity = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: DateTime(1990, 6, 15),
        country: 'Colombia',
        currency: 'COP',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = UserModel.fromEntity(entity);

      expect(model.id, 1);
      expect(model.fullName, 'John Doe');
      expect(model.birthDate, '1990-06-15');
      expect(model.country, 'Colombia');
    });

    test('should convert model to entity', () {
      const model = UserModel(
        id: 1,
        fullName: 'John Doe',
        birthDate: '1990-06-15',
        country: 'Colombia',
        currency: 'COP',
        createdAt: '2025-01-01T00:00:00.000',
        updatedAt: '2025-01-01T00:00:00.000',
      );

      final entity = model.toEntity();

      expect(entity.id, 1);
      expect(entity.fullName, 'John Doe');
      expect(entity.birthDate, DateTime(1990, 6, 15));
      expect(entity.country, 'Colombia');
    });

    test('should maintain data through conversions', () {
      // Entity -> Model -> Entity
      final originalEntity = UserEntity(
        id: 1,
        fullName: 'John Doe',
        birthDate: DateTime(1990, 6, 15),
        country: 'Colombia',
        currency: 'COP',
        createdAt: DateTime(2025, 1, 1),
        updatedAt: DateTime(2025, 1, 1),
      );

      final model = UserModel.fromEntity(originalEntity);
      final convertedEntity = model.toEntity();

      expect(convertedEntity.id, originalEntity.id);
      expect(convertedEntity.fullName, originalEntity.fullName);
      expect(convertedEntity.country, originalEntity.country);
      // Fechas se comparan por día (sin horas)
      expect(convertedEntity.birthDate.year, originalEntity.birthDate.year);
      expect(convertedEntity.birthDate.month, originalEntity.birthDate.month);
      expect(convertedEntity.birthDate.day, originalEntity.birthDate.day);
    });

    test('should implement Equatable correctly', () {
      final model1 = UserModel.fromMap(testMap);
      final model2 = UserModel.fromMap(testMap);

      expect(model1, model2);
      expect(model1.hashCode, model2.hashCode);
    });
  });
}
