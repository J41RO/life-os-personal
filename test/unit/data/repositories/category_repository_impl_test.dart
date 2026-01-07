import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance/core/errors/failures.dart';
import 'package:personal_finance/data/repositories/category_repository_impl.dart';
import 'package:personal_finance/domain/entities/category_entity.dart';
import 'package:personal_finance/data/datasources/local/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CategoryRepositoryImpl repository;
  late DatabaseHelper dbHelper;
  late Database db;
  late int testUserId;

  setUpAll(() {
    PathProviderPlatform.instance = MockPathProviderPlatform();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
  });

  setUp(() async {
    DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    dbHelper = DatabaseHelper.instance;
    try {
      db = await dbHelper.database;
      await db.delete('categories');
      await db.delete('users');
    } catch (_) {}

    repository = CategoryRepositoryImpl(databaseHelper: dbHelper);

    // Crear usuario de prueba
    testUserId = await db.insert('users', {
      'full_name': 'Test User',
      'birth_date': '1990-01-01',
      'country': 'Colombia',
      'currency': 'COP',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  });

  tearDown(() async {
    await dbHelper.close();
    DatabaseHelper.setTestDatabasePath(null);
  });

  group('CategoryRepositoryImpl', () {
    final testCategory = CategoryEntity(
      userId: 1, // updated in tests
      name: 'Alimentación',
      type: 'expense',
      icon: 'restaurant',
      color: '#FF5722',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should create category successfully', () async {
      final categoryToCreate = testCategory.copyWith(userId: testUserId);
      final result = await repository.createCategory(categoryToCreate);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (category) {
          expect(category.id, isNotNull);
          expect(category.name, testCategory.name);
          expect(category.type, testCategory.type);
        },
      );
    });

    test('should get category by id successfully', () async {
      final categoryToCreate = testCategory.copyWith(userId: testUserId);
      final createResult = await repository.createCategory(categoryToCreate);
      final createdCategory = createResult.getOrElse(() => throw Exception());

      final result = await repository.getCategory(createdCategory.id!);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (category) {
          expect(category.id, createdCategory.id);
          expect(category.name, testCategory.name);
        },
      );
    });

    test('should return failure when category not found', () async {
      final result = await repository.getCategory(9999);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<DatabaseFailure>()),
        (category) => fail('Should not return category'),
      );
    });

    test('should update category successfully', () async {
      final categoryToCreate = testCategory.copyWith(userId: testUserId);
      final createResult = await repository.createCategory(categoryToCreate);
      final createdCategory = createResult.getOrElse(() => throw Exception());

      final updatedCategory = createdCategory.copyWith(name: 'Comida');
      final result = await repository.updateCategory(updatedCategory);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (category) => expect(category.name, 'Comida'),
      );
    });

    test('should return failure when updating category without id', () async {
      final result = await repository.updateCategory(testCategory);

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (category) => fail('Should not return category'),
      );
    });

    test('should delete category successfully', () async {
      final categoryToCreate = testCategory.copyWith(userId: testUserId);
      final createResult = await repository.createCategory(categoryToCreate);
      final createdCategory = createResult.getOrElse(() => throw Exception());

      final result = await repository.deleteCategory(createdCategory.id!);

      expect(result.isRight(), true);

      final getResult = await repository.getCategory(createdCategory.id!);
      expect(getResult.isLeft(), true);
    });

    test('should get categories by user', () async {
      final category1 = testCategory.copyWith(
        userId: testUserId,
        name: 'Alimentación',
      );
      final category2 = testCategory.copyWith(
        userId: testUserId,
        name: 'Transporte',
      );

      await repository.createCategory(category1);
      await repository.createCategory(category2);

      final result = await repository.getCategoriesByUser(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (categories) {
          expect(categories.length, 2);
          // Ordenadas por nombre ASC check needs caution if DB order differs but logic says ASC
        },
      );
    });

    test('should get categories by type', () async {
      final expenseCategory = testCategory.copyWith(
        userId: testUserId,
        name: 'Alimentación',
        type: 'expense',
      );
      final incomeCategory = testCategory.copyWith(
        userId: testUserId,
        name: 'Salario',
        type: 'income',
      );

      await repository.createCategory(expenseCategory);
      await repository.createCategory(incomeCategory);

      final result =
          await repository.getCategoriesByType(testUserId, 'expense');

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (categories) {
          expect(categories.length, 1);
          expect(categories.first.name, 'Alimentación');
          expect(categories.first.type, 'expense');
        },
      );
    });

    test('should get root categories only', () async {
      final rootCategory = testCategory.copyWith(
        userId: testUserId,
        name: 'Root',
        parentId: null,
      );

      final createRootResult = await repository.createCategory(rootCategory);
      final createdRoot = createRootResult.getOrElse(() => throw Exception());

      final subCategory = testCategory.copyWith(
        userId: testUserId,
        name: 'Sub',
        parentId: createdRoot.id,
      );

      await repository.createCategory(subCategory);

      final result = await repository.getRootCategories(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (categories) {
          expect(categories.length, 1);
          expect(categories.first.name, 'Root');
          expect(categories.first.parentId, null);
        },
      );
    });

    test('should get subcategories', () async {
      final rootCategory = testCategory.copyWith(
        userId: testUserId,
        name: 'Root',
      );

      final createRootResult = await repository.createCategory(rootCategory);
      final createdRoot = createRootResult.getOrElse(() => throw Exception());

      final subCategory1 = testCategory.copyWith(
        userId: testUserId,
        name: 'Sub 1',
        parentId: createdRoot.id,
      );
      final subCategory2 = testCategory.copyWith(
        userId: testUserId,
        name: 'Sub 2',
        parentId: createdRoot.id,
      );

      await repository.createCategory(subCategory1);
      await repository.createCategory(subCategory2);

      final result = await repository.getSubcategories(createdRoot.id!);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (categories) {
          expect(categories.length, 2);
        },
      );
    });

    test('should return empty list when no categories exist', () async {
      final result = await repository.getCategoriesByUser(testUserId);

      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not return failure'),
        (categories) => expect(categories, isEmpty),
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
