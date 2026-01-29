import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/data/datasources/local/database.dart' as db;
import 'package:life_os_finance/data/datasources/local/user_local_data_source_impl.dart';
import 'package:life_os_finance/domain/entities/user_profile.dart';
import 'package:drift/native.dart';

void main() {
  late db.AppDatabase database;
  late UserLocalDataSourceImpl dataSource;

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = UserLocalDataSourceImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  final tUserProfile = UserProfile(
    id: '1',
    name: 'Test',
    currency: 'USD',
    privacyLevel: PrivacyLevel.private,
    email: 'test@test.com',
    birthDate: DateTime(1990, 1, 1),
  );

  test('should insert and retrieve user', () async {
    // act
    await dataSource.cacheUser(tUserProfile);
    final result = await dataSource.getUser();

    // assert
    expect(result.id, tUserProfile.id);
    expect(result.name, tUserProfile.name);
    expect(result.email, tUserProfile.email);
  });
}
