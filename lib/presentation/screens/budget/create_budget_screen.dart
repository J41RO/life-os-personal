import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/budget_entity.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/budget/budget_event.dart';
import '../../bloc/budget/budget_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_event.dart';
import '../../bloc/category/category_state.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../../domain/entities/category_entity.dart';

/// Screen to create or edit a budget.
class CreateBudgetScreen extends StatefulWidget {
  /// The budget to edit (optional).
  final BudgetEntity? budgetToEdit;

  /// Constructor
  const CreateBudgetScreen({super.key, this.budgetToEdit});

  @override
  State<CreateBudgetScreen> createState() => _CreateBudgetScreenState();
}

class _CreateBudgetScreenState extends State<CreateBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  CategoryEntity? _selectedCategory;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    // Load categories
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      context
          .read<CategoryBloc>()
          .add(GetUserCategoriesEvent(userId: userState.user.id!));
    }

    if (widget.budgetToEdit != null) {
      _amountController.text = widget.budgetToEdit!.amount.toString();
      _selectedCategory = widget.budgetToEdit!
          .category; // Might need finding from list to ensure equality
      _selectedMonth = widget.budgetToEdit!.month;
      _selectedYear = widget.budgetToEdit!.year;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _saveBudget() {
    if (_formKey.currentState!.validate() && _selectedCategory != null) {
      final userState = context.read<UserBloc>().state;
      if (userState is! UserLoaded) return;

      final amount = CurrencyFormatter.parse(_amountController.text);

      context.read<BudgetBloc>().add(CreateOrUpdateBudgetEvent(
            userId: userState.user.id!,
            categoryId: _selectedCategory!.id!,
            amount: amount,
            month: _selectedMonth,
            year: _selectedYear,
          ));
    } else if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una categoría')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BudgetBloc, BudgetState>(
      listener: (context, state) {
        if (state is BudgetActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
          Navigator.pop(context, true); // Return true to indicate success
        } else if (state is BudgetError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.budgetToEdit != null
              ? 'Editar Presupuesto'
              : 'Nuevo Presupuesto'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Category Selector
                        BlocBuilder<CategoryBloc, CategoryState>(
                          builder: (context, state) {
                            if (state is CategoriesLoaded) {
                              final expenseCategories = state.categories
                                  .where(
                                      (c) => c.type == 'expense' && c.isActive)
                                  .toList();

                              return InkWell(
                                onTap: () => _showCategorySelector(
                                    context, expenseCategories),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Categoría',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.category),
                                    suffixIcon: Icon(Icons.arrow_drop_down),
                                  ),
                                  child: Text(
                                    _selectedCategory?.name ??
                                        'Seleccionar categoría',
                                    style: TextStyle(
                                      color: _selectedCategory == null
                                          ? Theme.of(context).hintColor
                                          : Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color,
                                    ),
                                  ),
                                ),
                              );
                            }
                            return const CircularProgressIndicator();
                          },
                        ),
                        const SizedBox(height: 16),

                        // Amount Input
                        TextFormField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                              labelText: 'Monto Mensual',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.attach_money),
                              helperText: 'Ej: 200000 o 200.000,00'),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Requerido';
                            }
                            // Use sanitizer to check valid number
                            final parsed = CurrencyFormatter.parse(value);
                            if (parsed <= 0) {
                              return 'Número inválido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Month/Year (Read only for now or simple selector)
                        Row(
                          children: [
                            Expanded(
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Mes',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.calendar_today),
                                ),
                                child: Text('$_selectedMonth/$_selectedYear'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveBudget,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Guardar Presupuesto'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCategorySelector(
      BuildContext context, List<CategoryEntity> allCategories) {
    // 1. Filter parents and map children
    final parents = allCategories.where((c) => c.parentId == null).toList();

    // Sort parents by name
    parents.sort((a, b) => a.name.compareTo(b.name));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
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
                      final children = allCategories
                          .where((c) => c.parentId == parent.id)
                          .toList();

                      // Sort children
                      children.sort((a, b) => a.name.compareTo(b.name));

                      if (children.isEmpty) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Color(int.parse(
                                    (parent.color ?? 'FF9E9E9E')
                                        .replaceAll('#', ''),
                                    radix: 16))
                                .withValues(alpha: 0.2),
                            child: Icon(
                              _getIconData(parent.icon ?? 'category'),
                              color: Color(int.parse(
                                  (parent.color ?? 'FF9E9E9E')
                                      .replaceAll('#', ''),
                                  radix: 16)),
                            ),
                          ),
                          title: Text(parent.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          onTap: () {
                            setState(() {
                              _selectedCategory = parent;
                            });
                            Navigator.pop(context);
                          },
                        );
                      }

                      return ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: Color(int.parse(
                                  (parent.color ?? 'FF9E9E9E')
                                      .replaceAll('#', ''),
                                  radix: 16))
                              .withValues(alpha: 0.2),
                          child: Icon(
                            _getIconData(parent.icon ?? 'category'),
                            color: Color(int.parse(
                                (parent.color ?? 'FF9E9E9E')
                                    .replaceAll('#', ''),
                                radix: 16)),
                          ),
                        ),
                        title: Text(parent.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        children: [
                          // Option to select Parent itself
                          ListTile(
                            contentPadding:
                                const EdgeInsets.only(left: 72, right: 16),
                            title: Text('Todo en ${parent.name}',
                                style: const TextStyle(
                                    fontStyle: FontStyle.italic)),
                            onTap: () {
                              setState(() {
                                _selectedCategory = parent;
                              });
                              Navigator.pop(context);
                            },
                          ),
                          ...children.map((child) {
                            return ListTile(
                              contentPadding:
                                  const EdgeInsets.only(left: 72, right: 16),
                              leading: Icon(
                                _getIconData(child.icon ?? 'category'),
                                size: 20,
                                color: Colors.grey,
                              ),
                              title: Text(child.name),
                              onTap: () {
                                setState(() {
                                  _selectedCategory = child;
                                });
                                Navigator.pop(context);
                              },
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  IconData _getIconData(String iconName) {
    // Duplicate of method in BudgetCard, ideally shared.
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
}
