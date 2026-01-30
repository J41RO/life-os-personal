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

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          unselectedWidgetColor: Colors.grey,
        ),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(_getIcon(category.iconCode), color: color, size: 20),
          ),
          title: Text(
            category.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.add_circle_outline,
                  size: 20,
                  color: Color(0xFF6366F1),
                ),
                onPressed: () => _addSubCategory(context, category),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => _editCategory(context, category),
              ),
              const Icon(Icons.expand_more, color: Colors.grey),
            ],
          ),
          childrenPadding: const EdgeInsets.only(bottom: 12),
          children: category.subCategories
              .map((sub) => _SubCategoryTile(category: sub))
              .toList(),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: () => _editCategory(context, category),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIcon(category.iconCode),
                  color: color,
                  size: 16,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  category.name,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
              const Icon(Icons.edit_outlined, size: 16, color: Colors.grey),
            ],
          ),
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
}

const Map<String, IconData> _categoryIcons = {
  'home': Icons.home,
  'account_balance': Icons.account_balance,
  'business': Icons.business,
  'bolt': Icons.bolt,
  'water_drop': Icons.water_drop,
  'local_fire_department': Icons.local_fire_department,
  'language': Icons.language,
  'build': Icons.build,
  'weekend': Icons.weekend,
  'security': Icons.security,
  'restaurant': Icons.restaurant,
  'shopping_cart': Icons.shopping_cart,
  'ramen_dining': Icons.ramen_dining,
  'delivery_dining': Icons.delivery_dining,
  'coffee': Icons.coffee,
  'fastfood': Icons.fastfood,
  'liquor': Icons.liquor,
  'directions_car': Icons.directions_car,
  'local_gas_station': Icons.local_gas_station,
  'directions_bus': Icons.directions_bus,
  'local_taxi': Icons.local_taxi,
  'construction': Icons.construction,
  'local_car_wash': Icons.local_car_wash,
  'shield': Icons.shield,
  'description': Icons.description,
  'local_parking': Icons.local_parking,
  'medical_services': Icons.medical_services,
  'health_and_safety': Icons.health_and_safety,
  'vaccines': Icons.vaccines,
  'monitor_heart': Icons.monitor_heart,
  'medication': Icons.medication,
  'fitness_center': Icons.fitness_center,
  'psychology': Icons.psychology,
  'content_cut': Icons.content_cut,
  'school': Icons.school,
  'history_edu': Icons.history_edu,
  'laptop_chromebook': Icons.laptop_chromebook,
  'menu_book': Icons.menu_book,
  'terminal': Icons.terminal,
  'translate': Icons.translate,
  'theater_comedy': Icons.theater_comedy,
  'subscriptions': Icons.subscriptions,
  'movie': Icons.movie,
  'sports_esports': Icons.sports_esports,
  'nightlife': Icons.nightlife,
  'flight': Icons.flight,
  'palette': Icons.palette,
  'checkroom': Icons.checkroom,
  'business_center': Icons.business_center,
  'shopping_bag': Icons.shopping_bag,
  'watch': Icons.watch,
  'account_balance_wallet': Icons.account_balance_wallet,
  'credit_card': Icons.credit_card,
  'percent': Icons.percent,
  'payments': Icons.payments,
  'receipt_long': Icons.receipt_long,
  'analytics': Icons.analytics,
  'family_restroom': Icons.family_restroom,
  'child_care': Icons.child_care,
  'child_friendly': Icons.child_friendly,
  'toys': Icons.toys,
  'savings': Icons.savings,
  'pets': Icons.pets,
  'paid': Icons.paid,
  'work': Icons.work,
  'card_giftcard': Icons.card_giftcard,
  'badge': Icons.badge,
  'storefront': Icons.storefront,
  'show_chart': Icons.show_chart,
  'pie_chart': Icons.pie_chart,
  'real_estate_agent': Icons.real_estate_agent,
  'redeem': Icons.redeem,
  'settings_backup_restore': Icons.settings_backup_restore,
  'add_circle_outline': Icons.add_circle_outline,
  'category': Icons.category,
};

IconData _getIcon(String? code) {
  return _categoryIcons[code] ?? Icons.category;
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
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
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
                    onChanged: (val) {
                      if (val.length == 7 && val.startsWith('#')) {
                        setState(() => _selectedColor = val);
                      }
                    },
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
            const SizedBox(height: 24),
            const Text(
              'Seleccionar Icono',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            _IconSelector(
              selectedIcon: _selectedIcon,
              onIconSelected: (icon) => setState(() => _selectedIcon = icon),
              selectedColor: _selectedColor,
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

class _IconSelector extends StatelessWidget {
  final String selectedIcon;
  final Function(String) onIconSelected;
  final String selectedColor;

  const _IconSelector({
    required this.selectedIcon,
    required this.onIconSelected,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(selectedColor.replaceAll('#', '0xFF')));

    return Container(
      height: 200,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: _categoryIcons.length,
        itemBuilder: (context, index) {
          final entry = _categoryIcons.entries.elementAt(index);
          final isSelected = selectedIcon == entry.key;

          return InkWell(
            onTap: () => onIconSelected(entry.key),
            child: Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Icon(
                entry.value,
                color: isSelected ? color : Colors.grey,
                size: 20,
              ),
            ),
          );
        },
      ),
    );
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
