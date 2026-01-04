/// Contains default category data for seeding the database.
class DefaultCategories {
  // Iconos comunes
  /// Map of common icons used for default categories.
  static const Map<String, String> categoryIcons = {
    // Gastos - Necesidades
    'alimentacion': '🍔',
    'supermercado': '🛒',
    'restaurantes': '🍽️',
    'cafe': '☕',
    'transporte': '🚗',
    'gasolina': '⛽',
    'taxi': '🚕',
    'transporte_publico': '🚌',
    'vivienda': '🏠',
    'alquiler': '🏘️',
    'servicios': '💡',
    'mantenimiento': '🔧',
    'salud': '⚕️',
    'medico': '👨‍⚕️',
    'farmacia': '💊',
    'gym': '💪',

    // Gastos - Estilo de Vida
    'entretenimiento': '🎮',
    'cine': '🎬',
    'streaming': '📺',
    'musica': '🎵',
    'compras': '🛍️',
    'ropa': '👔',
    'tecnologia': '💻',
    'accesorios': '⌚',
    'educacion': '📚',
    'cursos': '🎓',
    'libros': '📖',
    'idiomas': '🗣️',
    'viajes': '✈️',
    'hoteles': '🏨',
    'tours': '🗺️',
    'souvenirs': '🎁',

    // Gastos - Otros
    'mascotas': '🐕',
    'veterinario': '🏥',
    'comida_mascotas': '🦴',
    'regalos': '🎁',
    'donaciones': '❤️',
    'seguros': '🛡️',
    'impuestos': '📋',
    'otros_gastos': '📦',

    // Ingresos
    'salario': '💰',
    'sueldo_fijo': '💵',
    'bonos': '🎯',
    'comisiones': '📈',
    'freelance': '💼',
    'proyectos': '🚀',
    'consultoria': '👨‍💼',
    'servicios_freelance': '🔨',
    'inversiones': '📊',
    'dividendos': '💹',
    'intereses': '🏦',
    'acciones': '📈',
    'negocios': '🏢',
    'ventas': '🛒',
    'alquileres_ingreso': '🏠',
    'otros_ingresos': '💸',
    'reembolsos': '↩️',
    'regalos_recibidos': '🎁',
  };

  /// Returns a list of default categories formatted as maps for database insertion.
  static List<Map<String, dynamic>> getDefaultCategories() {
    return [
      // ==================== GASTOS ====================
      // Necesidades Básicas
      {
        'name': 'Alimentación',
        'type': 'expense',
        'icon': '🍔',
        'color': '#FF6B6B',
        'subcategories': [
          {'name': 'Supermercado', 'icon': '🛒'},
          {'name': 'Restaurantes', 'icon': '🍽️'},
          {'name': 'Cafeterías', 'icon': '☕'},
          {'name': 'Comida Rápida', 'icon': '🍕'},
        ],
      },
      {
        'name': 'Transporte',
        'type': 'expense',
        'icon': '🚗',
        'color': '#4ECDC4',
        'subcategories': [
          {'name': 'Gasolina', 'icon': '⛽'},
          {'name': 'Taxi/Uber', 'icon': '🚕'},
          {'name': 'Transporte Público', 'icon': '🚌'},
          {'name': 'Mantenimiento Vehículo', 'icon': '🔧'},
          {'name': 'Parqueadero', 'icon': '🅿️'},
        ],
      },
      {
        'name': 'Vivienda',
        'type': 'expense',
        'icon': '🏠',
        'color': '#95E1D3',
        'subcategories': [
          {'name': 'Alquiler/Hipoteca', 'icon': '🏘️'},
          {'name': 'Servicios Públicos', 'icon': '💡'},
          {'name': 'Internet/Cable', 'icon': '📡'},
          {'name': 'Mantenimiento', 'icon': '🔧'},
          {'name': 'Muebles/Decoración', 'icon': '🛋️'},
        ],
      },
      {
        'name': 'Salud',
        'type': 'expense',
        'icon': '⚕️',
        'color': '#F38181',
        'subcategories': [
          {'name': 'Médico', 'icon': '👨‍⚕️'},
          {'name': 'Medicamentos', 'icon': '💊'},
          {'name': 'Seguro Médico', 'icon': '🏥'},
          {'name': 'Gimnasio', 'icon': '💪'},
          {'name': 'Bienestar', 'icon': '🧘'},
        ],
      },

      // Estilo de Vida
      {
        'name': 'Entretenimiento',
        'type': 'expense',
        'icon': '🎮',
        'color': '#A8E6CF',
        'subcategories': [
          {'name': 'Cine/Teatro', 'icon': '🎬'},
          {'name': 'Streaming', 'icon': '📺'},
          {'name': 'Videojuegos', 'icon': '🎮'},
          {'name': 'Música', 'icon': '🎵'},
          {'name': 'Eventos', 'icon': '🎪'},
        ],
      },
      {
        'name': 'Compras',
        'type': 'expense',
        'icon': '🛍️',
        'color': '#FFD93D',
        'subcategories': [
          {'name': 'Ropa', 'icon': '👔'},
          {'name': 'Zapatos', 'icon': '👟'},
          {'name': 'Accesorios', 'icon': '⌚'},
          {'name': 'Tecnología', 'icon': '💻'},
          {'name': 'Hobbies', 'icon': '🎨'},
        ],
      },
      {
        'name': 'Educación',
        'type': 'expense',
        'icon': '📚',
        'color': '#6C5CE7',
        'subcategories': [
          {'name': 'Cursos', 'icon': '🎓'},
          {'name': 'Libros', 'icon': '📖'},
          {'name': 'Material Estudio', 'icon': '📝'},
          {'name': 'Idiomas', 'icon': '🗣️'},
          {'name': 'Certificaciones', 'icon': '🏆'},
        ],
      },
      {
        'name': 'Viajes',
        'type': 'expense',
        'icon': '✈️',
        'color': '#74B9FF',
        'subcategories': [
          {'name': 'Vuelos', 'icon': '✈️'},
          {'name': 'Hoteles', 'icon': '🏨'},
          {'name': 'Tours', 'icon': '🗺️'},
          {'name': 'Comida en Viajes', 'icon': '🍴'},
          {'name': 'Souvenirs', 'icon': '🎁'},
        ],
      },

      // Otros
      {
        'name': 'Mascotas',
        'type': 'expense',
        'icon': '🐕',
        'color': '#FD79A8',
        'subcategories': [
          {'name': 'Veterinario', 'icon': '🏥'},
          {'name': 'Comida', 'icon': '🦴'},
          {'name': 'Juguetes', 'icon': '🎾'},
          {'name': 'Grooming', 'icon': '✂️'},
        ],
      },
      {
        'name': 'Regalos y Donaciones',
        'type': 'expense',
        'icon': '🎁',
        'color': '#FF7675',
        'subcategories': [
          {'name': 'Regalos Cumpleaños', 'icon': '🎂'},
          {'name': 'Regalos Navidad', 'icon': '🎄'},
          {'name': 'Caridad', 'icon': '❤️'},
          {'name': 'Donaciones', 'icon': '🤝'},
        ],
      },
      {
        'name': 'Finanzas',
        'type': 'expense',
        'icon': '💳',
        'color': '#636E72',
        'subcategories': [
          {'name': 'Seguros', 'icon': '🛡️'},
          {'name': 'Impuestos', 'icon': '📋'},
          {'name': 'Comisiones Bancarias', 'icon': '🏦'},
          {'name': 'Intereses', 'icon': '📊'},
        ],
      },
      {
        'name': 'Otros Gastos',
        'type': 'expense',
        'icon': '📦',
        'color': '#B2BEC3',
        'subcategories': [
          {'name': 'Misceláneos', 'icon': '🔀'},
          {'name': 'Emergencias', 'icon': '🚨'},
        ],
      },

      // ==================== INGRESOS ====================
      {
        'name': 'Salario',
        'type': 'income',
        'icon': '💰',
        'color': '#00B894',
        'subcategories': [
          {'name': 'Sueldo Base', 'icon': '💵'},
          {'name': 'Bonos', 'icon': '🎯'},
          {'name': 'Horas Extra', 'icon': '⏰'},
          {'name': 'Comisiones', 'icon': '📈'},
        ],
      },
      {
        'name': 'Freelance',
        'type': 'income',
        'icon': '💼',
        'color': '#00CEC9',
        'subcategories': [
          {'name': 'Proyectos', 'icon': '🚀'},
          {'name': 'Consultoría', 'icon': '👨‍💼'},
          {'name': 'Servicios', 'icon': '🔨'},
        ],
      },
      {
        'name': 'Inversiones',
        'type': 'income',
        'icon': '📊',
        'color': '#6C5CE7',
        'subcategories': [
          {'name': 'Dividendos', 'icon': '💹'},
          {'name': 'Intereses', 'icon': '🏦'},
          {'name': 'Venta de Acciones', 'icon': '📈'},
          {'name': 'Criptomonedas', 'icon': '₿'},
        ],
      },
      {
        'name': 'Negocios',
        'type': 'income',
        'icon': '🏢',
        'color': '#FDCB6E',
        'subcategories': [
          {'name': 'Ventas', 'icon': '🛒'},
          {'name': 'Servicios', 'icon': '🔧'},
          {'name': 'Alquileres', 'icon': '🏠'},
        ],
      },
      {
        'name': 'Otros Ingresos',
        'type': 'income',
        'icon': '💸',
        'color': '#55EFC4',
        'subcategories': [
          {'name': 'Reembolsos', 'icon': '↩️'},
          {'name': 'Regalos Recibidos', 'icon': '🎁'},
          {'name': 'Premios', 'icon': '🏆'},
          {'name': 'Misceláneos', 'icon': '🔀'},
        ],
      },
    ];
  }
}
