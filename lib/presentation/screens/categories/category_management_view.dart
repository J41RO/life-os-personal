import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/presentation/bloc/category/category_bloc.dart';
import 'package:life_os_finance/presentation/bloc/auth/auth_bloc.dart';
import 'package:uuid/uuid.dart';

class CategoryManagementView extends StatefulWidget {
  const CategoryManagementView({super.key});

  @override
  State<CategoryManagementView> createState() => _CategoryManagementViewState();
}

class _CategoryManagementViewState extends State<CategoryManagementView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCategories();
  }

  void _loadCategories() {
    context.read<CategoryBloc>().add(
      const LoadCategories(CategoryType.expense),
    );
    context.read<CategoryBloc>().add(const LoadCategories(CategoryType.income));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text(
          'Gestionar Categorías',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Egresos'),
            Tab(text: 'Ingresos'),
          ],
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          indicatorColor: const Color(0xFF6366F1),
          unselectedLabelColor: Colors.grey,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CategoryList(type: CategoryType.expense),
          _CategoryList(type: CategoryType.income),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditCategorySheet(
          context,
          type: _tabController.index == 0
              ? CategoryType.expense
              : CategoryType.income,
        ),
        backgroundColor: const Color(0xFF6366F1),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showEditCategorySheet(
    BuildContext context, {
    required CategoryType type,
    Category? category,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditCategorySheet(type: type, category: category),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final CategoryType type;

  const _CategoryList({required this.type});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is CategoryLoaded) {
          final categories = state.categories
              .where((c) => c.type == type)
              .toList();
          if (categories.isEmpty) {
            return const Center(
              child: Text(
                'No hay categorías',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryExpansionTile(category: category);
            },
          );
        } else if (state is CategoryError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        return const Center(
          child: Text('Cargando...', style: TextStyle(color: Colors.grey)),
        );
      },
      buildWhen: (previous, current) => current is CategoryLoaded,
    );
  }
}

class _CategoryExpansionTile extends StatelessWidget {
  final Category category;

  const _CategoryExpansionTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = Color(
      int.parse(category.colorHex?.replaceAll('#', '0xFF') ?? '0xFF94A3B8'),
    );

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(_getIcon(category.iconCode), color: color, size: 20),
        ),
        title: Text(
          category.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline,
                size: 20,
                color: Colors.grey,
              ),
              onPressed: () => _addSubCategory(context, category),
            ),
            IconButton(
              icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
              onPressed: () => _editCategory(context, category),
            ),
          ],
        ),
        children: category.subCategories
            .map((sub) => _SubCategoryTile(category: sub))
            .toList(),
      ),
    );
  }

  void _addSubCategory(BuildContext context, Category parent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditCategorySheet(type: parent.type, parentId: parent.id),
    );
  }

  void _editCategory(BuildContext context, Category category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          EditCategorySheet(type: category.type, category: category),
    );
  }

  IconData _getIcon(String? code) {
    switch (code) {
      case 'work':
        return Icons.work;
      case 'payments':
        return Icons.payments;
      case 'badge':
        return Icons.badge;
      case 'redeem':
        return Icons.redeem;
      case 'account_balance':
        return Icons.account_balance;
      case 'real_estate_agent':
        return Icons.real_estate_agent;
      case 'pie_chart':
        return Icons.pie_chart;
      case 'savings':
        return Icons.savings;
      case 'home':
        return Icons.home;
      case 'key':
        return Icons.key;
      case 'build':
        return Icons.build;
      case 'bolt':
        return Icons.bolt;
      case 'restaurant':
        return Icons.restaurant;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'delivery_dining':
        return Icons.delivery_dining;
      case 'coffee':
        return Icons.coffee;
      case 'directions_car':
        return Icons.directions_car;
      case 'local_gas_station':
        return Icons.local_gas_station;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'local_parking':
        return Icons.local_parking;
      case 'medical_services':
        return Icons.medical_services;
      case 'medication':
        return Icons.medication;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'school':
        return Icons.school;
      case 'laptop_chromebook':
        return Icons.laptop_chromebook;
      case 'movie':
        return Icons.movie;
      case 'subscriptions':
        return Icons.subscriptions;
      case 'flight':
        return Icons.flight;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'credit_score':
        return Icons.credit_score;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      case 'fastfood':
        return Icons.fastfood;
      case 'show_chart':
        return Icons.show_chart;
      default:
        return Icons.category;
    }
  }
}

class _SubCategoryTile extends StatelessWidget {
  final Category category;

  const _SubCategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = Color(
      int.parse(category.colorHex?.replaceAll('#', '0xFF') ?? '0xFF94A3B8'),
    );

    return Padding(
      padding: const EdgeInsets.only(left: 32.0),
      child: ListRow(
        leading: Icon(_getIcon(category.iconCode), color: color, size: 18),
        title: Text(
          category.name,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, size: 16, color: Colors.grey),
          onPressed: () => _editCategory(context, category),
        ),
      ),
    );
  }

  void _editCategory(BuildContext context, Category category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          EditCategorySheet(type: category.type, category: category),
    );
  }

  IconData _getIcon(String? code) {
    // Usamos el mismo mapeo centralizado si lo hubiera, o repetimos por ahora
    switch (code) {
      case 'work':
        return Icons.work;
      case 'payments':
        return Icons.payments;
      case 'badge':
        return Icons.badge;
      case 'redeem':
        return Icons.redeem;
      case 'account_balance':
        return Icons.account_balance;
      case 'real_estate_agent':
        return Icons.real_estate_agent;
      case 'pie_chart':
        return Icons.pie_chart;
      case 'savings':
        return Icons.savings;
      case 'home':
        return Icons.home;
      case 'key':
        return Icons.key;
      case 'build':
        return Icons.build;
      case 'bolt':
        return Icons.bolt;
      case 'restaurant':
        return Icons.restaurant;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'delivery_dining':
        return Icons.delivery_dining;
      case 'coffee':
        return Icons.coffee;
      case 'directions_car':
        return Icons.directions_car;
      case 'local_gas_station':
        return Icons.local_gas_station;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'local_parking':
        return Icons.local_parking;
      case 'medical_services':
        return Icons.medical_services;
      case 'medication':
        return Icons.medication;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'school':
        return Icons.school;
      case 'laptop_chromebook':
        return Icons.laptop_chromebook;
      case 'movie':
        return Icons.movie;
      case 'subscriptions':
        return Icons.subscriptions;
      case 'flight':
        return Icons.flight;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'credit_score':
        return Icons.credit_score;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      case 'fastfood':
        return Icons.fastfood;
      case 'show_chart':
        return Icons.show_chart;
      default:
        return Icons.category;
    }
  }
}

class EditCategorySheet extends StatefulWidget {
  final CategoryType type;
  final Category? category;
  final String? parentId;

  const EditCategorySheet({
    super.key,
    required this.type,
    this.category,
    this.parentId,
  });

  @override
  State<EditCategorySheet> createState() => _EditCategorySheetState();
}

class _EditCategorySheetState extends State<EditCategorySheet> {
  late TextEditingController _nameController;
  String _selectedIcon = 'category';
  String _selectedColor = '#6366F1';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedIcon = widget.category?.iconCode ?? 'category';
    _selectedColor = widget.category?.colorHex ?? '#6366F1';
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.category != null;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isEditing ? 'Editar Categoría' : 'Nueva Categoría',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nombre',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Color Hexadecimal',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) => setState(() => _selectedColor = val),
                    controller: TextEditingController(text: _selectedColor),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: '#RRGGBB',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Color(
                      int.parse(_selectedColor.replaceAll('#', '0xFF')),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Guardar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (isEditing) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _delete,
                  child: const Text(
                    'Eliminar Categoría',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _save() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated || authState is AuthLocked) {
      final user = authState is Authenticated
          ? authState.user
          : (authState as AuthLocked).user;
      final userId = user.id;
      final category = Category(
        id: widget.category?.id ?? const Uuid().v4(),
        userId: userId,
        name: _nameController.text,
        iconCode: _selectedIcon,
        colorHex: _selectedColor,
        parentId: widget.parentId ?? widget.category?.parentId,
        type: widget.type,
      );
      context.read<CategoryBloc>().add(SaveCategory(category));
      Navigator.pop(context);
    }
  }

  void _delete() {
    if (widget.category != null) {
      context.read<CategoryBloc>().add(
        DeleteCategory(widget.category!.id, widget.category!.type),
      );
      Navigator.pop(context);
    }
  }
}

class ListRow extends StatelessWidget {
  final Widget leading;
  final Widget title;
  final Widget? trailing;

  const ListRow({
    super.key,
    required this.leading,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 16),
          Expanded(child: title),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
