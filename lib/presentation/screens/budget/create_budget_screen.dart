import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/budget_entity.dart';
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

      final amount = double.parse(_amountController.text);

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
                            List<CategoryEntity> expenseCategories = [];
                            if (state is CategoriesLoaded) {
                              // Filter only expense categories
                              expenseCategories = state.categories
                                  .where(
                                      (c) => c.type == 'expense' && c.isActive)
                                  .toList();
                            }

                            // Attempt to re-select category if existing but not same object instance
                            if (widget.budgetToEdit != null &&
                                _selectedCategory != null &&
                                expenseCategories.isNotEmpty) {
                              try {
                                // Find the category in the list that matches the ID
                                final matching = expenseCategories.firstWhere(
                                    (c) => c.id == _selectedCategory!.id);
                                if (_selectedCategory != matching) {
                                  _selectedCategory = matching;
                                }
                              } catch (_) {}
                            }

                            return DropdownButtonFormField<CategoryEntity>(
                              // ignore: deprecated_member_use
                              value: _selectedCategory,
                              decoration: const InputDecoration(
                                labelText: 'Categoría',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.category),
                              ),
                              items: expenseCategories.map((category) {
                                return DropdownMenuItem(
                                  value: category,
                                  child: Row(
                                    children: [
                                      Icon(
                                          _getIconData(
                                              category.icon ?? 'category'),
                                          color: Color(int.parse(
                                              (category.color ?? 'FF9E9E9E')
                                                  .replaceAll('#', ''),
                                              radix: 16))),
                                      const SizedBox(width: 8),
                                      Text(category.name),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedCategory = value;
                                });
                              },
                              validator: (value) =>
                                  value == null ? 'Requerido' : null,
                            );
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
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Requerido';
                            }
                            if (double.tryParse(value) == null) {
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
