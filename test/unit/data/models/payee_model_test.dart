import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/data/models/payee_model.dart';
import 'package:personal_finance/domain/entities/payee_entity.dart';

void main() {
  final tPayeeModel = PayeeModel(
    id: 1,
    userId: 1,
    name: 'Walmart',
    type: 'business',
    createdAt: DateTime.parse('2025-01-01T00:00:00.000'),
    updatedAt: DateTime.parse('2025-01-01T00:00:00.000'),
  );

  test('should be a subclass of PayeeEntity', () async {
    expect(tPayeeModel, isA<PayeeEntity>());
  });

  group('fromJson', () {
    test('should return a valid model from JSON', () async {
      final Map<String, dynamic> jsonMap = {
        'id': 1,
        'user_id': 1,
        'name': 'Walmart',
        'type': 'business',
        'icon': null,
        'created_at': '2025-01-01T00:00:00.000',
        'updated_at': '2025-01-01T00:00:00.000',
      };
      final result = PayeeModel.fromJson(jsonMap);
      expect(result, tPayeeModel);
    });
  });

  group('toJson', () {
    test('should return a JSON map containing proper data', () async {
      final result = tPayeeModel.toJson();
      final expectedMap = {
        'id': 1,
        'user_id': 1,
        'name': 'Walmart',
        'type': 'business',
        'icon': null,
        'created_at': '2025-01-01T00:00:00.000',
        'updated_at': '2025-01-01T00:00:00.000',
      };
      expect(result, expectedMap);
    });
  });
}
