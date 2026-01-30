import 'package:flutter_test/flutter_test.dart';
import 'package:life_os_finance/data/datasources/local/database.dart' as db;
import 'package:life_os_finance/data/datasources/local/seeder/default_categories_seeder.dart';
import 'package:drift/native.dart';

void main() {
  late db.AppDatabase database;
  late DefaultCategoriesSeeder seeder;
  const tUserId = 'user-123';

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    seeder = DefaultCategoriesSeeder(database, tUserId);
  });

  tearDown(() async {
    await database.close();
  });

  test('should seed default categories when database is empty', () async {
    // act
    await seeder.seed();

    // assert
    final allCategories = await database.select(database.categories).get();

    // Debería haber un número significativo de categorías (según DefaultCategoriesSeeder)
    expect(allCategories.length, greaterThan(20));

    // Verificar algunas categorías clave
    final incomeCats = allCategories.where((c) => c.type == 'income').toList();
    final expenseCats = allCategories
        .where((c) => c.type == 'expense')
        .toList();

    expect(incomeCats, isNotEmpty);
    expect(expenseCats, isNotEmpty);

    // Verificar jerarquía (subcategorías)
    final subCats = allCategories.where((c) => c.parentId != null).toList();
    expect(subCats, isNotEmpty);

    // Verificar que pertenecen al usuario correcto
    for (var cat in allCategories) {
      expect(cat.userId, tUserId);
    }
  });

  test('should not seed if categories already exist for the user', () async {
    // arrange: insert one category manually
    await database
        .into(database.categories)
        .insert(
          db.CategoriesCompanion.insert(
            id: 'existing-id',
            userId: tUserId,
            name: 'Existing',
            type: 'expense',
          ),
        );

    // act
    await seeder.seed();

    // assert
    final allCategories = await database.select(database.categories).get();
    expect(allCategories.length, 1);
    expect(allCategories.first.name, 'Existing');
  });
}
