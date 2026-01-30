import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database.dart';

class DefaultCategoriesSeeder {
  final AppDatabase db;
  final String userId;

  DefaultCategoriesSeeder(this.db, this.userId);

  Future<void> seed() async {
    // Verificar si ya existen categorías para este usuario
    final existing = await (db.select(
      db.categories,
    )..where((t) => t.userId.equals(userId))).get();
    if (existing.isNotEmpty) return;

    final uuid = const Uuid();

    // --- 🏠 VIVIENDA ---
    final catVivienda = await _createCategory(
      id: uuid.v4(),
      name: 'Vivienda',
      icon: 'home',
      color: '#3F51B5',
      type: 'expense',
    );
    final viviendaSubs = [
      ('Alquiler / Hipoteca', 'key'),
      ('Impuestos Prediales', 'account_balance'),
      ('Administración / Condominio', 'business'),
      ('Energía Eléctrica', 'bolt'),
      ('Agua / Acueducto', 'water_drop'),
      ('Gas', 'local_fire_department'),
      ('Internet / TV / Teléfono Fijo', 'language'),
      ('Mantenimiento / Reparaciones', 'build'),
      ('Muebles / Decoración', 'weekend'),
      ('Seguro de Hogar', 'security'),
    ];
    for (final sub in viviendaSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#5C6BC0',
        type: 'expense',
        parentId: catVivienda,
      );
    }

    // --- 🍔 ALIMENTACIÓN ---
    final catAlimentacion = await _createCategory(
      id: uuid.v4(),
      name: 'Alimentación',
      icon: 'restaurant',
      color: '#FF9800',
      type: 'expense',
    );
    final alimentacionSubs = [
      ('Mercado / Supermercado', 'shopping_cart'),
      ('Restaurantes (Salidas)', 'ramen_dining'),
      ('Domicilios (Apps)', 'delivery_dining'),
      ('Café / Snacks / Antojos', 'coffee'),
      ('Almuerzo Laboral', 'fastfood'),
      ('Bebidas / Licores', 'liquor'),
    ];
    for (final sub in alimentacionSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#FFA726',
        type: 'expense',
        parentId: catAlimentacion,
      );
    }

    // --- 🚗 TRANSPORTE ---
    final catTransporte = await _createCategory(
      id: uuid.v4(),
      name: 'Transporte',
      icon: 'directions_car',
      color: '#F44336',
      type: 'expense',
    );
    final transporteSubs = [
      ('Gasolina / Combustible', 'local_gas_station'),
      ('Transporte Público (Bus/Metro)', 'directions_bus'),
      ('Taxi / Uber / Apps', 'local_taxi'),
      ('Mantenimiento Mecánico', 'construction'),
      ('Lavado / Embellecimiento', 'local_car_wash'),
      ('SOAT / Seguros Vehículo', 'shield'),
      ('Impuestos Vehiculares', 'description'),
      ('Peajes / Parqueaderos', 'local_parking'),
    ];
    for (final sub in transporteSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#EF5350',
        type: 'expense',
        parentId: catTransporte,
      );
    }

    // --- 💊 SALUD Y BIENESTAR ---
    final catSalud = await _createCategory(
      id: uuid.v4(),
      name: 'Salud y Bienestar',
      icon: 'medical_services',
      color: '#E91E63',
      type: 'expense',
    );
    final saludSubs = [
      ('EPS / Seguro Médico', 'health_and_safety'),
      ('Medicina Prepagada', 'vaccines'),
      ('Consultas Médicas / Copagos', 'monitor_heart'),
      ('Farmacia / Medicamentos', 'medication'),
      ('Odontología', 'medical_services'),
      ('Gimnasio / Deportes', 'fitness_center'),
      ('Terapia / Psicología', 'psychology'),
      ('Barbería / Peluquería / Spa', 'content_cut'),
    ];
    for (final sub in saludSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#EC407A',
        type: 'expense',
        parentId: catSalud,
      );
    }

    // --- 🎓 EDUCACIÓN Y DESARROLLO ---
    final catEducacion = await _createCategory(
      id: uuid.v4(),
      name: 'Educación y Desarrollo',
      icon: 'school',
      color: '#9C27B0',
      type: 'expense',
    );
    final educacionSubs = [
      ('Matrícula Universidad / Colegio', 'history_edu'),
      ('Cursos Online / Talleres', 'laptop_chromebook'),
      ('Libros / Materiales', 'menu_book'),
      ('Software / Herramientas', 'terminal'),
      ('Idiomas', 'translate'),
    ];
    for (final sub in educacionSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#AB47BC',
        type: 'expense',
        parentId: catEducacion,
      );
    }

    // --- 🎉 ENTRETENIMIENTO Y OCIO ---
    final catOcio = await _createCategory(
      id: uuid.v4(),
      name: 'Entretenimiento y Ocio',
      icon: 'theater_comedy',
      color: '#673AB7',
      type: 'expense',
    );
    final ocioSubs = [
      ('Suscripciones (Netflix, Spotify, etc.)', 'subscriptions'),
      ('Cine / Teatro / Conciertos', 'movie'),
      ('Videojuegos', 'sports_esports'),
      ('Salidas Nocturnas / Bares', 'nightlife'),
      ('Vacaciones / Viajes', 'flight'),
      ('Hobbies', 'palette'),
    ];
    for (final sub in ocioSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#7E57C2',
        type: 'expense',
        parentId: catOcio,
      );
    }

    // --- 👗 ROPA Y ACCESORIOS ---
    final catRopa = await _createCategory(
      id: uuid.v4(),
      name: 'Ropa y Accesorios',
      icon: 'checkroom',
      color: '#009688',
      type: 'expense',
    );
    final ropaSubs = [
      ('Ropa Casual', 'checkroom'),
      ('Ropa Trabajo', 'business_center'),
      ('Zapatos', 'shopping_bag'),
      ('Accesorios / Joyería', 'watch'),
    ];
    for (final sub in ropaSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#26A69A',
        type: 'expense',
        parentId: catRopa,
      );
    }

    // --- 💳 FINANCIERO ---
    final catFinanciero = await _createCategory(
      id: uuid.v4(),
      name: 'Financiero',
      icon: 'account_balance_wallet',
      color: '#607D8B',
      type: 'expense',
    );
    final financieroSubs = [
      ('Pago Tarjeta de Crédito (Capital)', 'credit_card'),
      ('Intereses Tarjeta de Crédito', 'percent'),
      ('Cuota Préstamo Personal', 'payments'),
      ('Comisiones Bancarias', 'receipt_long'),
      ('Asesoría Financiera / Contable', 'analytics'),
    ];
    for (final sub in financieroSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#78909C',
        type: 'expense',
        parentId: catFinanciero,
      );
    }

    // --- 👶 DEPENDIENTES (HIJOS/MASCOTAS) ---
    final catDependientes = await _createCategory(
      id: uuid.v4(),
      name: 'Dependientes (Hijos/Mascotas)',
      icon: 'family_restroom',
      color: '#795548',
      type: 'expense',
    );
    final dependienteSubs = [
      ('Colegio / Jardín', 'child_care'),
      ('Ropa Hijos', 'child_friendly'),
      ('Juguetes', 'toys'),
      ('Mesada', 'savings'),
      ('Comida Mascotas', 'pets'),
      ('Veterinaria', 'medical_services'),
    ];
    for (final sub in dependienteSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#8D6E63',
        type: 'expense',
        parentId: catDependientes,
      );
    }

    // --- 💼 INGRESOS ---
    final catIngresos = await _createCategory(
      id: uuid.v4(),
      name: 'Ingresos',
      icon: 'paid',
      color: '#4CAF50',
      type: 'income',
    );
    final ingresosSubs = [
      ('Salario / Nómina', 'work'),
      ('Bonificaciones / Primas', 'card_giftcard'),
      ('Honorarios / Freelance', 'badge'),
      ('Ventas de Productos', 'storefront'),
      ('Rendimientos Inversiones', 'show_chart'),
      ('Dividendos', 'pie_chart'),
      ('Arriendos Recibidos', 'real_estate_agent'),
      ('Regalos / Donaciones', 'redeem'),
      ('Reembolsos', 'settings_backup_restore'),
      ('Otros Ingresos', 'add_circle_outline'),
    ];
    for (final sub in ingresosSubs) {
      await _createCategory(
        id: uuid.v4(),
        name: sub.$1,
        icon: sub.$2,
        color: '#66BB6A',
        type: 'income',
        parentId: catIngresos,
      );
    }
  }

  Future<String> _createCategory({
    required String id,
    required String name,
    required String icon,
    required String color,
    required String type,
    String? parentId,
  }) async {
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            userId: userId,
            name: name,
            iconCode: Value(icon),
            colorHex: Value(color),
            type: type,
            parentId: Value(parentId),
          ),
        );
    return id;
  }
}
