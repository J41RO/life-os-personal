import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_event.dart';
import '../../bloc/category/category_state.dart';
import '../../../domain/entities/category_entity.dart';

/// Screen for creating a new category or subcategory.
class CreateCategoryScreen extends StatelessWidget {
  /// The ID of the user creating the category.
  final int userId;

  /// The type of category to create (e.g., 'expense', 'income').
  final String type;

  /// The optional parent category if creating a subcategory.
  final CategoryEntity? parentCategory;

  /// Creates a [CreateCategoryScreen].
  const CreateCategoryScreen({
    super.key,
    required this.userId,
    required this.type,
    this.parentCategory,
    this.categoryToEdit,
  });

  /// The category to edit (optional).
  final CategoryEntity? categoryToEdit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoryBloc>(),
      child: CreateCategoryView(
        userId: userId,
        type: type,
        parentCategory: parentCategory,
        categoryToEdit: categoryToEdit,
      ),
    );
  }
}

/// Internal widget to handle the form logic for creating a category.
class CreateCategoryView extends StatefulWidget {
  /// The ID of the user.
  final int userId;

  /// The type of category.
  final String type;

  /// The optional parent category.
  final CategoryEntity? parentCategory;

  /// Creates a [CreateCategoryView].
  const CreateCategoryView({
    super.key,
    required this.userId,
    required this.type,
    this.parentCategory,
    this.categoryToEdit,
  });

  /// The category to edit (optional).
  final CategoryEntity? categoryToEdit;

  @override
  State<CreateCategoryView> createState() => _CreateCategoryViewState();
}

class _CreateCategoryViewState extends State<CreateCategoryView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _colorController = TextEditingController();

  String _selectedIcon = '📦';
  String _selectedColor = '#2196F3';

  // Iconos comunes por tipo
  final Map<String, List<String>> _iconsByType = {
    'expense': [
      '🍕',
      '🍔',
      '🍟',
      '🌭',
      '🥓',
      '🍱',
      '🍛',
      '🍜',
      '🍝',
      '🍠',
      '🍢',
      '🍣',
      '🍤',
      '🍥',
      '🍡',
      '🥟',
      '🥡',
      '🍦',
      '🍧',
      '🍨',
      '🍩',
      '🍪',
      '🎂',
      '🍰',
      '🧁',
      '🥧',
      '🍫',
      '🍬',
      '🍭',
      '🍮',
      '🍯',
      '🍼',
      '🥛',
      '☕',
      '🍵',
      '🍶',
      '🍾',
      '🍷',
      '🍸',
      '🍹',
      '🍺',
      '🍻',
      '🥂',
      '🥃',
      '🥤',
      '🛒',
      '🍽️',
      '🚗',
      '⛽',
      '🚕',
      '🚌',
      '🏠',
      '💡',
      '🔧',
      '⚕️',
      '💊',
      '💪',
      '🎮',
      '🎬',
      '📺',
      '🎵',
      '🛍️',
      '👔',
      '💻',
      '⌚',
      '📚',
      '🎓',
      '📖',
      '✈️',
      '🏨',
      '🐕',
      '🎁',
      '💳',
    ],
    'income': [
      '💰',
      '💵',
      '🎯',
      '📈',
      '💼',
      '🚀',
      '👨‍💼',
      '📊',
      '💹',
      '🏦',
      '🏢',
      '🛒',
      '🏠',
      '💸',
      '↩️',
      '🎁',
      '🏆',
      '🔀',
    ],
  };

  final List<String> _colors = [
    '#2196F3',
    '#4CAF50',
    '#F44336',
    '#FF9800',
    '#9C27B0',
    '#00BCD4',
    '#795548',
    '#607D8B',
    '#FF6B6B',
    '#4ECDC4',
    '#95E1D3',
    '#F38181',
    '#A8E6CF',
    '#FFD93D',
    '#6C5CE7',
    '#74B9FF',
    '#FD79A8',
    '#FF7675',
    '#636E72',
    '#B2BEC3',
  ];

  @override
  void initState() {
    super.initState();
    // Icono por defecto según el tipo
    // Icono por defecto según el tipo
    final icons = _iconsByType[widget.type] ?? _iconsByType['expense']!;

    if (widget.categoryToEdit != null) {
      _nameController.text = widget.categoryToEdit!.name;
      _selectedIcon = widget.categoryToEdit!.icon ?? icons.first;
      _selectedColor = widget.categoryToEdit!.color ?? '#2196F3';
    } else {
      _selectedIcon = icons.first;
    }
    _colorController.text = _selectedColor;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _createCategory() {
    if (_formKey.currentState!.validate()) {
      if (widget.categoryToEdit != null) {
        context.read<CategoryBloc>().add(
              UpdateCategoryEvent(
                category: widget.categoryToEdit!.copyWith(
                  name: _nameController.text.trim(),
                  icon: _selectedIcon,
                  color: _selectedColor,
                ),
              ),
            );
      } else {
        context.read<CategoryBloc>().add(
              CreateCategoryEvent(
                userId: widget.userId,
                name: _nameController.text.trim(),
                type: widget.type,
                icon: _selectedIcon,
                color: _selectedColor,
                parentId: widget.parentCategory?.id,
              ),
            );
      }
    }
  }

  Color _hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final isSubcategory = widget.parentCategory != null ||
        widget.categoryToEdit?.parentId != null;
    final isEditing = widget.categoryToEdit != null;
    final title = isEditing
        ? (isSubcategory ? 'Editar Subcategoría' : 'Editar Categoría')
        : (isSubcategory ? 'Nueva Subcategoría' : 'Nueva Categoría');

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: BlocConsumer<CategoryBloc, CategoryState>(
        listener: (context, state) {
          if (state is CategoryCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  widget.categoryToEdit != null
                      ? '¡Categoría actualizada!'
                      : (isSubcategory
                          ? '¡Subcategoría creada!'
                          : '¡Categoría creada!'),
                ),
                backgroundColor: Colors.green,
              ),
            );

            Future.delayed(const Duration(milliseconds: 500), () {
              if (!context.mounted) return;
              Navigator.of(context).pop(true);
            });
          } else if (state is CategoryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is CategoryLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isSubcategory)
                    Card(
                      color: Colors.blue.withValues(alpha: 0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Text(
                              widget.parentCategory!.icon ?? '❓',
                              style: const TextStyle(fontSize: 32),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Categoría padre:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  widget.parentCategory!.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (isSubcategory) const SizedBox(height: 16),

                  Text(
                    '📝 Información',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Nombre
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: isSubcategory
                          ? 'Nombre de subcategoría'
                          : 'Nombre de categoría',
                      hintText: 'Ej: Supermercado',
                      prefixIcon: const Icon(Icons.label),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Por favor ingresa un nombre';
                      }
                      if (value.trim().length < 2) {
                        return 'El nombre debe tener al menos 2 caracteres';
                      }
                      return null;
                    },
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Tipo
                  TextFormField(
                    initialValue:
                        widget.type == 'expense' ? 'Gasto' : 'Ingreso',
                    decoration: const InputDecoration(
                      labelText: 'Tipo',
                      prefixIcon: Icon(Icons.category),
                      border: OutlineInputBorder(),
                    ),
                    enabled: false,
                  ),
                  const SizedBox(height: 24),

                  // Icono
                  Text(
                    '🎨 Personalización',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Text('Icono actual: '),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _hexToColor(_selectedColor)
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _selectedIcon,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'O escribe un emoji',
                            hintText: 'Ej: 🍕',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onChanged: (value) {
                            if (value.isNotEmpty) {
                              // Tomar solo el primer caracter (o emoji)
                              // Nota: Emojis pueden ser múltiples code units.
                              // Usamos caracteres visibles.
                              if (value.characters.isNotEmpty) {
                                setState(() {
                                  _selectedIcon = value.characters.first;
                                });
                              }
                            }
                          },
                          maxLength: 1, // Limitar visualmente
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Selector de iconos
                  const Text('Selecciona un icono:'),
                  const SizedBox(height: 8),
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 6,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: _iconsByType[widget.type]!.length,
                      itemBuilder: (context, index) {
                        final icon = _iconsByType[widget.type]![index];
                        final isSelected = icon == _selectedIcon;

                        return GestureDetector(
                          onTap: isLoading
                              ? null
                              : () {
                                  setState(() => _selectedIcon = icon);
                                },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _hexToColor(_selectedColor)
                                      .withValues(alpha: 0.2)
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? _hexToColor(_selectedColor)
                                    : Colors.grey.withValues(alpha: 0.3),
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                icon,
                                style: const TextStyle(fontSize: 28),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Selector de color
                  const Text('Selecciona un color:'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _colors.map((color) {
                      final isSelected = color == _selectedColor;
                      return GestureDetector(
                        onTap: isLoading
                            ? null
                            : () {
                                setState(() {
                                  _selectedColor = color;
                                  _colorController.text = color;
                                });
                              },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _hexToColor(color),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.black
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Manual Hex Input
                  TextFormField(
                    controller: _colorController,
                    decoration: const InputDecoration(
                      labelText: 'O escribe un código Hex',
                      hintText: '#9C27B0',
                      prefixIcon: Icon(Icons.colorize),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      String color = value.trim();
                      if (!color.startsWith('#')) {
                        color = '#$color';
                      }
                      // Simple regex for hex color (6 or 8 chars)
                      if (RegExp(r'^#?([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$')
                          .hasMatch(color)) {
                        setState(() {
                          _selectedColor = color;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 32),

                  // Botón crear
                  ElevatedButton(
                    onPressed: isLoading ? null : _createCategory,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            isEditing
                                ? 'GUARDAR CAMBIOS'
                                : (isSubcategory
                                    ? 'CREAR SUBCATEGORÍA'
                                    : 'CREAR CATEGORÍA'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
