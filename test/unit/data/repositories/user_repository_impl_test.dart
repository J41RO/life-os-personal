import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/data/repositories/user_repository_impl.dart';
import 'package:personal_finance/domain/entities/user_entity.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late UserRepositoryImpl repository;
  late DatabaseHelper dbHelper;
  late Database db;

  setUpAll(() {
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
  });

  setUp(() async {
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    dbHelper = DatabaseHelper.instance;
    // Ensure we start with a fresh database but using the helper's initialization
    try {
      db = await dbHelper.database;
      await db.delete('users');
    } catch (e) {
      // Ignore if DB not ready
    }

    repository = UserRepositoryImpl(databaseHelper: dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
    DatabaseHelper.setTestDatabasePath(null);
  });

  group('UserRepositoryImpl', () {
    final testUser = UserEntity(
      // id will be assigned by DB
      fullName: 'Test User',
      birthDate: DateTime(1990, 1, 1),
      country: 'Colombia',
      currency: 'COP',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should create user successfully', () async {
      final result = await repository.createUser(testUser);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (user) {
          expect(user.id, isNotNull);
          expect(user.fullName, testUser.fullName);
          expect(user.country, testUser.country);
        },
      );
    });

    test('should get user by id successfully', () async {
      // Crear usuario primero
      final createResult = await repository.createUser(testUser);
      final createdUser = createResult
          .getOrElse(() => throw Exception('Failed to create user'));

      // Obtener usuario
      final result = await repository.getUser(createdUser.id!);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (user) {
          expect(user.id, createdUser.id);
          expect(user.fullName, testUser.fullName);
        },
      );
    });

    test('should return failure when user not found', () async {
      final result = await repository.getUser(9999);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (user) => fail('Should not return user'),
      );
    });

    test('should update user successfully', () async {
      // Crear usuario
      final createResult = await repository.createUser(testUser);
      final createdUser = createResult
          .getOrElse(() => throw Exception('Failed to create user'));

      // Actualizar usuario
      final updatedUser = createdUser.copyWith(fullName: 'Updated Name');
      final result = await repository.updateUser(updatedUser);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (user) => expect(user.fullName, 'Updated Name'),
      );

      // Verificar en DB
      final getResult = await repository.getUser(createdUser.id!);
      getResult.fold(
        (failure) => fail('Should not return failure'),
        (user) => expect(user.fullName, 'Updated Name'),
      );
    });

    test('should return failure when updating user without id', () async {
      final result =
          await repository.updateUser(testUser); // testUser has no ID

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (user) => fail('Should not return user'),
      );
    });

    test('should delete user successfully', () async {
      // Crear usuario
      final createResult = await repository.createUser(testUser);
      final createdUser = createResult
          .getOrElse(() => throw Exception('Failed to create user'));

      // Eliminar usuario
      final result = await repository.deleteUser(createdUser.id!);

      expect(result.isRight(), true);

      // Verificar que no existe
      final getResult = await repository.getUser(createdUser.id!);
      expect(getResult.isLeft(), true);
    });

    test('should return failure when deleting non-existent user', () async {
      final result = await repository.deleteUser(9999);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (_) => {}, // Success, it returned failure as expected
      );
    });

    test('should get current user successfully', () async {
      // Crear usuario
      await repository.createUser(testUser);

      // Obtener usuario actual
      final result = await repository.getCurrentUser();

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (user) {
          expect(user, isNotNull);
          expect(user!.fullName, testUser.fullName);
        },
      );
    });

    test('should return null when no users exist', () async {
      // Ensure DB is empty (setUp does this, but good to be explicit for logic)
      final result = await repository.getCurrentUser();

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (user) => expect(user, isNull),
      );
    });
  });
}

class MockPathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async {
    return '.';
  }

  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '.';
  }
}
