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

    // --- INGRESOS (INCOME) ---
    // Activos
    final catIngresosActivos = await _createCategory(
      id: uuid.v4(),
      name: 'Ingresos Activos',
      icon: 'work',
      color: '#4CAF50',
      type: 'income',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Salarios',
      icon: 'payments',
      color: '#66BB6A',
      type: 'income',
      parentId: catIngresosActivos,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Honorarios',
      icon: 'badge',
      color: '#81C784',
      type: 'income',
      parentId: catIngresosActivos,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Comisiones/Bonos',
      icon: 'redeem',
      color: '#A5D6A7',
      type: 'income',
      parentId: catIngresosActivos,
    );

    // Pasivos
    final catIngresosPasivos = await _createCategory(
      id: uuid.v4(),
      name: 'Ingresos Pasivos',
      icon: 'account_balance',
      color: '#009688',
      type: 'income',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Rentas',
      icon: 'real_estate_agent',
      color: '#26A69A',
      type: 'income',
      parentId: catIngresosPasivos,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Dividendos',
      icon: 'pie_chart',
      color: '#4DB6AC',
      type: 'income',
      parentId: catIngresosPasivos,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Intereses',
      icon: 'savings',
      color: '#80CBC4',
      type: 'income',
      parentId: catIngresosPasivos,
    );

    // --- EGRESOS (EXPENSES) ---
    // Vivienda
    final catVivienda = await _createCategory(
      id: uuid.v4(),
      name: 'Vivienda y Hogar',
      icon: 'home',
      color: '#3F51B5',
      type: 'expense',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Alquiler/Hipoteca',
      icon: 'key',
      color: '#5C6BC0',
      type: 'expense',
      parentId: catVivienda,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Mantenimiento',
      icon: 'build',
      color: '#7986CB',
      type: 'expense',
      parentId: catVivienda,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Servicios Básicos',
      icon: 'bolt',
      color: '#9FA8DA',
      type: 'expense',
      parentId: catVivienda,
    );

    // Alimentación
    final catAlimentacion = await _createCategory(
      id: uuid.v4(),
      name: 'Alimentación',
      icon: 'restaurant',
      color: '#FF9800',
      type: 'expense',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Supermercado',
      icon: 'shopping_cart',
      color: '#FFA726',
      type: 'expense',
      parentId: catAlimentacion,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Restaurantes/Delivery',
      icon: 'delivery_dining',
      color: '#FFB74D',
      type: 'expense',
      parentId: catAlimentacion,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Snacks/Café',
      icon: 'coffee',
      color: '#FFCC80',
      type: 'expense',
      parentId: catAlimentacion,
    );

    // Transporte
    final catTransporte = await _createCategory(
      id: uuid.v4(),
      name: 'Transporte',
      icon: 'directions_car',
      color: '#F44336',
      type: 'expense',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Combustible',
      icon: 'local_gas_station',
      color: '#EF5350',
      type: 'expense',
      parentId: catTransporte,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Transporte Público',
      icon: 'directions_bus',
      color: '#E57373',
      type: 'expense',
      parentId: catTransporte,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Peajes/Parqueo',
      icon: 'local_parking',
      color: '#EF9A9A',
      type: 'expense',
      parentId: catTransporte,
    );

    // Salud
    final catSalud = await _createCategory(
      id: uuid.v4(),
      name: 'Salud y Cuidado',
      icon: 'medical_services',
      color: '#E91E63',
      type: 'expense',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Farmacia',
      icon: 'medication',
      color: '#EC407A',
      type: 'expense',
      parentId: catSalud,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Gimnasio/Deporte',
      icon: 'fitness_center',
      color: '#F06292',
      type: 'expense',
      parentId: catSalud,
    );

    // Educación
    final catEducacion = await _createCategory(
      id: uuid.v4(),
      name: 'Educación',
      icon: 'school',
      color: '#9C27B0',
      type: 'expense',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Cursos/Talleres',
      icon: 'laptop_chromebook',
      color: '#AB47BC',
      type: 'expense',
      parentId: catEducacion,
    );

    // Ocio
    final catOcio = await _createCategory(
      id: uuid.v4(),
      name: 'Entretenimiento',
      icon: 'movie',
      color: '#673AB7',
      type: 'expense',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Suscripciones',
      icon: 'subscriptions',
      color: '#7E57C2',
      type: 'expense',
      parentId: catOcio,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Viajes',
      icon: 'flight',
      color: '#9575CD',
      type: 'expense',
      parentId: catOcio,
    );

    // Obligaciones
    final catObligaciones = await _createCategory(
      id: uuid.v4(),
      name: 'Obligaciones',
      icon: 'receipt_long',
      color: '#607D8B',
      type: 'expense',
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Préstamos/Deudas',
      icon: 'credit_score',
      color: '#78909C',
      type: 'expense',
      parentId: catObligaciones,
    );
    await _createCategory(
      id: uuid.v4(),
      name: 'Impuestos',
      icon: 'account_balance_wallet',
      color: '#90A4AE',
      type: 'expense',
      parentId: catObligaciones,
    );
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
