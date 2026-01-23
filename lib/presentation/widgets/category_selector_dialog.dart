import 'package:flutter/material.dart';
import '../../domain/entities/category_entity.dart';

class CategorySelectorDialog extends StatefulWidget {
  final List<CategoryEntity> categories;
  final List<CategoryEntity> allCategories;
  final int? selectedId;

  const CategorySelectorDialog({
    super.key,
    required this.categories,
    required this.allCategories,
    this.selectedId,
  });

  @override
  State<CategorySelectorDialog> createState() => _CategorySelectorDialogState();
}

class _CategorySelectorDialogState extends State<CategorySelectorDialog> {
  final Set<int> _expandedCategories = {};

  @override
  void initState() {
    super.initState();
    if (widget.selectedId != null) {
      _expandSelectedCategory();
    }
  }

  void _expandSelectedCategory() {
    try {
      final selected = widget.allCategories.firstWhere(
        (c) => c.id == widget.selectedId,
      );
      if (selected.parentId != null) {
        _expandedCategories.add(selected.parentId!);
      }
    } catch (_) {}
  }

  Color _hexToColor(String? hexString) {
    if (hexString == null) return Colors.grey;
    final buffer = StringBuffer();
    if (hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    try {
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si 'categories' ya viene filtrado como padres, lo usamos.
    // Si no, filtramos por parentId == null.
    // Asumimos que el caller pasa la lista de padres en 'categories'.
    final parentCategories =
        widget.categories; // Ya son padres según contrato original

    return AlertDialog(
      title: const Text('Seleccionar Categoría'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: parentCategories.length,
          itemBuilder: (context, index) {
            final category = parentCategories[index];
            final subcategories = widget.allCategories
                .where((c) => c.parentId == category.id)
                .toList();
            final isExpanded = _expandedCategories.contains(category.id);

            return Column(
              children: [
                ListTile(
                  selected: category.id == widget.selectedId,
                  selectedTileColor:
                      Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _hexToColor(category.color).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        category.icon ?? '?',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  title: Text(category.name),
                  subtitle: subcategories.isNotEmpty
                      ? Text('${subcategories.length} subcategorías')
                      : null,
                  trailing: subcategories.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            isExpanded ? Icons.expand_less : Icons.expand_more,
                          ),
                          onPressed: () {
                            setState(() {
                              if (isExpanded) {
                                _expandedCategories.remove(category.id);
                              } else {
                                _expandedCategories.add(category.id!);
                              }
                            });
                          },
                        )
                      : null,
                  onTap: () {
                    Navigator.of(context).pop(category);
                  },
                ),
                if (isExpanded && subcategories.isNotEmpty)
                  Container(
                    color: Colors.grey.withValues(alpha: 0.1),
                    padding: const EdgeInsets.only(left: 32),
                    child: Column(
                      children: subcategories.map((sub) {
                        return ListTile(
                          selected: sub.id == widget.selectedId,
                          selectedTileColor: Theme.of(context)
                              .primaryColor
                              .withValues(alpha: 0.1),
                          leading: Text(
                            sub.icon ?? '?',
                            style: const TextStyle(fontSize: 20),
                          ),
                          title: Text(sub.name),
                          onTap: () {
                            Navigator.of(context).pop(sub);
                          },
                        );
                      }).toList(),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
