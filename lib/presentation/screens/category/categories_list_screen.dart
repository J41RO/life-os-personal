import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';

import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_event.dart';
import '../../bloc/category/category_state.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../../domain/entities/category_entity.dart';
import 'create_category_screen.dart';
import '../../widgets/category_selector_dialog.dart';

/// Screen that displays the list of user categories.
class CategoriesListScreen extends StatelessWidget {
  /// Creates a [CategoriesListScreen].
  const CategoriesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoryBloc>(),
      child: const CategoriesListView(),
    );
  }
}

/// Internal widget to display the category list with state.
class CategoriesListView extends StatefulWidget {
  /// Creates a [CategoriesListView].
  const CategoriesListView({super.key});

  @override
  State<CategoriesListView> createState() => _CategoriesListViewState();
}

class _CategoriesListViewState extends State<CategoriesListView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isSeeding = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Escuchar cambios para actualizar el FAB
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
    _loadCategories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadCategories() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      context.read<CategoryBloc>().add(
            GetUserCategoriesEvent(userId: userState.user.id!),
          );
    }
  }

  Future<void> _seedDefaultCategories() async {
    final userState = context.read<UserBloc>().state;
    if (userState is! UserLoaded) return;

    setState(() => _isSeeding = true);

    context.read<CategoryBloc>().add(
          SeedCategoriesEvent(userId: userState.user.id!),
        );
  }

  void _showCategoryOptions(CategoryEntity category) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Editar'),
              onTap: () {
                Navigator.pop(context);
                _editCategory(category);
              },
            ),
            ListTile(
              leading: const Icon(Icons.merge_type),
              title: const Text('Fusionar'),
              onTap: () {
                Navigator.pop(context);
                _mergeCategory(category);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text(
                'Eliminar',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(category);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(CategoryEntity category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar categoría?'),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${category.name}"? '
          '${category.parentId == null ? "Esto también eliminará sus subcategorías." : ""}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deactivateCategory(category);
            },
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deactivateCategory(CategoryEntity category) {
    context.read<CategoryBloc>().add(
          DeactivateCategoryEvent(categoryId: category.id!),
        );

    Future.delayed(const Duration(milliseconds: 500), () {
      _loadCategories();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Categoría eliminada'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _addSubcategory(CategoryEntity parent) async {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => CreateCategoryScreen(
            userId: userState.user.id!,
            type: parent.type,
            parentCategory: parent,
          ),
        ),
      );

      if (result == true && mounted) {
        _loadCategories();
      }
    }
  }

  void _editCategory(CategoryEntity category) async {
    final userState = context.read<UserBloc>().state;
    final categoryState = context.read<CategoryBloc>().state;
    CategoryEntity? parent;

    if (category.parentId != null && categoryState is CategoriesLoaded) {
      try {
        parent = categoryState.categories.firstWhere(
          (c) => c.id == category.parentId,
        );
      } catch (_) {
        // Parent not found?
      }
    }

    if (userState is UserLoaded) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => CreateCategoryScreen(
            userId: userState.user.id!,
            type: category.type,
            categoryToEdit: category,
            parentCategory: parent,
          ),
        ),
      );

      if (result == true && mounted) {
        _loadCategories();
      }
    }
  }

  void _mergeCategory(CategoryEntity source) async {
    final state = context.read<CategoryBloc>().state;
    if (state is! CategoriesLoaded) return;
    final userState = context.read<UserBloc>().state;
    if (userState is! UserLoaded) return;

    // Filter valid destinations
    // 1. Same type (Expense/Income)
    // 2. Not the source itself
    // 3. Not a child of source (if source is parent) to avoid cycles
    final validDestinations = state.categories.where((c) {
      if (c.type != source.type) return false;
      if (c.id == source.id) return false;
      if (c.parentId == source.id) return false; // Child of source
      return true;
    }).toList();

    if (validDestinations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('No hay otras categorías disponibles para fusionar.')),
      );
      return;
    }

    // Show Selector
    // We need to pass 'categories' (parents) and 'allCategories' to the dialog.
    // We should pass the filtered list as 'allCategories', and derive parents from it?
    // The dialog expects 'allCategories' to expand children.
    // If we filter 'allCategories', we might break structure if we filter out a parent but keep child?
    // But here we filtered logic.
    // Let's pass 'validDestinations' as 'allCategories', and 'parents' as roots of it.
    final parents = validDestinations.where((c) => c.parentId == null).toList();

    final destination = await showDialog<CategoryEntity>(
      context: context,
      builder: (_) => CategorySelectorDialog(
        categories: parents, // Valid Parents
        allCategories: validDestinations, // Valid All
        // selectedId? None.
      ),
    );

    if (destination != null && mounted) {
      // Confirm
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar Fusión'),
          content: Text(
              '¿Estás seguro de fusionar "${source.name}" en "${destination.name}"?\n\n'
              '• Todas las transacciones de "${source.name}" se moverán a "${destination.name}".\n'
              '• Las subcategorías de "${source.name}" se moverán a "${destination.name}".\n'
              '• La categoría "${source.name}" será ELIMINADA permanentemente.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Fusionar'),
            ),
          ],
        ),
      );

      if (confirmed == true && mounted) {
        context.read<CategoryBloc>().add(
              MergeCategoriesEvent(
                sourceId: source.id!,
                destinationId: destination.id!,
                userId: userState.user.id!,
              ),
            );
        Navigator.pop(context); // Close options bottom sheet if open?
        // Actually _mergeCategory is called AFTER pop of bottom sheet.
        // So we are good.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Gastos', icon: Icon(Icons.trending_down)),
            Tab(text: 'Ingresos', icon: Icon(Icons.trending_up)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Cargar categorías predefinidas',
            onPressed: _isSeeding ? null : _seedDefaultCategories,
          ),
        ],
      ),
      body: BlocConsumer<CategoryBloc, CategoryState>(
        listener: (context, state) {
          if (state is CategoryError) {
            setState(() => _isSeeding = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is CategoriesLoaded && _isSeeding) {
            setState(() => _isSeeding = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('¡Categorías predefinidas creadas con éxito!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          if (_isSeeding) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Creando categorías predefinidas...'),
                ],
              ),
            );
          }

          if (state is CategoryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CategoriesLoaded) {
            final expenseCategories = state.categories
                .where((c) => c.type == 'expense' && c.parentId == null)
                .toList();
            final incomeCategories = state.categories
                .where((c) => c.type == 'income' && c.parentId == null)
                .toList();

            return TabBarView(
              controller: _tabController,
              children: [
                _buildCategoryList(
                  expenseCategories,
                  state.categories,
                  'expense',
                ),
                _buildCategoryList(
                  incomeCategories,
                  state.categories,
                  'income',
                ),
              ],
            );
          }

          return const Center(
            child: Text('No hay categorías'),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final userState = context.read<UserBloc>().state;
          if (userState is UserLoaded) {
            final type = _tabController.index == 0 ? 'expense' : 'income';
            final result = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => CreateCategoryScreen(
                  userId: userState.user.id!,
                  type: type,
                ),
              ),
            );

            if (result == true && mounted) {
              _loadCategories();
            }
          }
        },
        icon: const Icon(Icons.add),
        label: Text(_tabController.index == 0
            ? 'Nueva Categoría de Gasto'
            : 'Nueva Categoría de Ingreso'),
      ),
    );
  }

  Widget _buildCategoryList(
    List<CategoryEntity> parentCategories,
    List<CategoryEntity> allCategories,
    String type,
  ) {
    if (parentCategories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type == 'expense' ? Icons.trending_down : Icons.trending_up,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'No hay categorías de ${type == 'expense' ? 'gastos' : 'ingresos'}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Crea una categoría o carga las predefinidas',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadCategories();
      },
      child: ReorderableListView.builder(
        padding: const EdgeInsets.only(
          left: 8,
          right: 8,
          top: 8,
          bottom: 80, // Espacio para el FAB
        ),
        itemCount: parentCategories.length,
        itemBuilder: (context, index) {
          final category = parentCategories[index];
          final subcategories =
              allCategories.where((c) => c.parentId == category.id).toList();

          return Container(
            key: ValueKey(category.id),
            child: _CategoryCard(
              category: category,
              subcategories: subcategories,
              onTap: () => _showCategoryOptions(category),
              onAddSubcategory: () => _addSubcategory(category),
              onSubcategoryTap: (sub) => _showCategoryOptions(sub),
            ),
          );
        },
        onReorder: (int oldIndex, int newIndex) {
          setState(() {
            if (oldIndex < newIndex) {
              newIndex -= 1;
            }
            final CategoryEntity item = parentCategories.removeAt(oldIndex);
            parentCategories.insert(newIndex, item);
          });

          // Dispatch reorder event
          // We only reorder the parents here.
          // IMPORTANT: We need to send the repository the logic to update these IDs.
          // Since our logic updates 'display_order' for the list passed,
          // passing just the parent categories is fine, they will get indices 0..N.
          context.read<CategoryBloc>().add(
                ReorderCategoriesEvent(categories: parentCategories),
              );
        },
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final CategoryEntity category;
  final List<CategoryEntity> subcategories;
  final VoidCallback onTap;
  final VoidCallback onAddSubcategory;
  final Function(CategoryEntity) onSubcategoryTap;

  const _CategoryCard({
    required this.category,
    required this.subcategories,
    required this.onTap,
    required this.onAddSubcategory,
    required this.onSubcategoryTap,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isExpanded = false;

  Color _hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final hasSubcategories = widget.subcategories.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _hexToColor(widget.category.color ?? '#9E9E9E')
                    .withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  widget.category.icon ?? '❓',
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            title: Text(
              widget.category.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              hasSubcategories
                  ? '${widget.subcategories.length} subcategorías'
                  : 'Sin subcategorías',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  onPressed: widget.onAddSubcategory,
                  tooltip: 'Agregar subcategoría',
                ),
                if (hasSubcategories)
                  IconButton(
                    icon: Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                    ),
                    onPressed: () {
                      setState(() => _isExpanded = !_isExpanded);
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onPressed: widget.onTap,
                ),
              ],
            ),
          ),
          if (_isExpanded && hasSubcategories)
            Container(
              color: Colors.grey.withValues(alpha: 0.1),
              padding: const EdgeInsets.only(left: 32, right: 8, bottom: 8),
              child: Column(
                children: widget.subcategories.map((sub) {
                  return ListTile(
                    dense: true,
                    leading: Text(
                      sub.icon ?? '❓',
                      style: const TextStyle(fontSize: 20),
                    ),
                    title: Text(sub.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_vert, size: 18),
                      onPressed: () => widget.onSubcategoryTap(sub),
                    ),
                    onTap: () {
                      // Opcional: ver detalle
                    },
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
