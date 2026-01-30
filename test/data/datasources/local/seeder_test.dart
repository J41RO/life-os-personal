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

  test(
    'should seed exactly 10 main categories with their subcategories',
    () async {
      // act
      await seeder.seed();

      // assert
      final allCategories = await database.select(database.categories).get();
      final mainCategories = allCategories
          .where((c) => c.parentId == null)
          .toList();

      // Debería haber 10 categorías raíz
      expect(mainCategories.length, 10);

      final mainNames = mainCategories.map((c) => c.name).toList();
      expect(
        mainNames,
        containsAll([
          'Vivienda',
          'Alimentación',
          'Transporte',
          'Salud y Bienestar',
          'Educación y Desarrollo',
          'Entretenimiento y Ocio',
          'Ropa y Accesorios',
          'Financiero',
          'Dependientes (Hijos/Mascotas)',
          'Ingresos',
        ]),
      );

      // Verificar que cada categoría principal tiene subcategorías
      for (var main in mainCategories) {
        final subs = allCategories.where((c) => c.parentId == main.id).toList();
        expect(
          subs,
          isNotEmpty,
          reason: 'Category ${main.name} should have subcategories',
        );
      }

      // Verificar colores e iconos (ejemplo de uno)
      final vivienda = mainCategories.firstWhere((c) => c.name == 'Vivienda');
      expect(vivienda.iconCode, 'home');
      expect(vivienda.type, 'expense');

      final ingresos = mainCategories.firstWhere((c) => c.name == 'Ingresos');
      expect(ingresos.type, 'income');
    },
  );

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
