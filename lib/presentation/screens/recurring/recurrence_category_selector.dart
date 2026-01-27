import 'package:flutter/material.dart';

import '../../../../domain/entities/category_entity.dart';

class RecurrenceCategorySelectorSheet extends StatefulWidget {
  final List<CategoryEntity> categories;
  final Function(CategoryEntity) onSelected;

  const RecurrenceCategorySelectorSheet({
    super.key,
    required this.categories,
    required this.onSelected,
  });

  @override
  State<RecurrenceCategorySelectorSheet> createState() =>
      _RecurrenceCategorySelectorSheetState();
}

class _RecurrenceCategorySelectorSheetState
    extends State<RecurrenceCategorySelectorSheet> {
  final Set<int> _expandedCategories = {};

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

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'comida':
        return Icons.restaurant;
      case 'transporte':
        return Icons.directions_car;
      case 'casa':
        return Icons.home;
      case 'entretenimiento':
        return Icons.movie;
      case 'salud':
        return Icons.local_hospital;
      case 'educacion':
        return Icons.school;
      case 'banco':
        return Icons.account_balance;
      case 'regalo':
        return Icons.card_giftcard;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'fitness_center':
        return Icons.fitness_center;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Organize categories: parents and children
    final parents = widget.categories.where((c) => c.parentId == null).toList();
    parents.sort((a, b) => a.name.compareTo(b.name));

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Seleccionar Categoría',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: parents.length,
                itemBuilder: (context, index) {
                  final parent = parents[index];
                  final children = widget.categories
                      .where((c) => c.parentId == parent.id)
                      .toList();
                  children.sort((a, b) => a.name.compareTo(b.name));

                  final isExpanded = _expandedCategories.contains(parent.id);

                  return Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              _hexToColor(parent.color).withValues(alpha: 0.2),
                          child: Icon(
                            _getIconData(parent.icon ?? 'category'),
                            color: _hexToColor(parent.color),
                          ),
                        ),
                        title: Text(parent.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: children.isNotEmpty
                            ? IconButton(
                                icon: Icon(isExpanded
                                    ? Icons.expand_less
                                    : Icons.expand_more),
                                onPressed: () {
                                  setState(() {
                                    if (isExpanded) {
                                      _expandedCategories.remove(parent.id);
                                    } else {
                                      _expandedCategories.add(parent.id!);
                                    }
                                  });
                                },
                              )
                            : null,
                        onTap: () {
                          if (children.isEmpty) {
                            widget.onSelected(parent);
                          } else {
                            setState(() {
                              if (isExpanded) {
                                _expandedCategories.remove(parent.id);
                              } else {
                                _expandedCategories.add(parent.id!);
                              }
                            });
                          }
                        },
                      ),
                      if (isExpanded && children.isNotEmpty)
                        Container(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.black12
                              : Colors.grey[50],
                          padding: const EdgeInsets.only(left: 16),
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding:
                                    const EdgeInsets.only(left: 56, right: 16),
                                title: Text('Todo en ${parent.name}',
                                    style: const TextStyle(
                                        fontStyle: FontStyle.italic)),
                                onTap: () => widget.onSelected(parent),
                              ),
                              ...children.map((child) {
                                return ListTile(
                                  contentPadding: const EdgeInsets.only(
                                      left: 56, right: 16),
                                  leading: Icon(
                                    _getIconData(child.icon ?? 'category'),
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                  title: Text(child.name),
                                  onTap: () => widget.onSelected(child),
                                );
                              }),
                            ],
                          ),
                        )
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
