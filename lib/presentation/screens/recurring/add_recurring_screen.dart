import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/recurring_transaction_entity.dart';
import '../../../../domain/entities/account_entity.dart';
import '../../../../domain/entities/category_entity.dart';
import '../../bloc/recurring/recurring_bloc.dart';
import '../../bloc/recurring/recurring_event.dart';
import '../../bloc/recurring/recurring_state.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_event.dart';
import '../../bloc/account/account_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_event.dart';
import '../../bloc/category/category_state.dart';
import 'recurrence_category_selector.dart';

class AddRecurringScreen extends StatefulWidget {
  final int userId;
  final RecurringTransactionEntity? existingTransaction;

  const AddRecurringScreen(
      {super.key, required this.userId, this.existingTransaction});

  @override
  State<AddRecurringScreen> createState() => _AddRecurringScreenState();
}

class _AddRecurringScreenState extends State<AddRecurringScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late double _amount;
  late String _description;
  late Frequency _frequency;

  late DateTime _nextRunDate;
  int? _startAccountId;
  int? _categoryId;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    _type = existing?.type ?? 'expense';
    _amount = existing?.amount ?? 0.0;
    _description = existing?.description ?? '';
    _frequency = existing?.frequency ?? Frequency.monthly;

    _nextRunDate = existing?.nextRunDate ?? DateTime.now();
    _startAccountId = existing?.accountId;
    _categoryId = existing?.categoryId;

    if (existing != null) {
      _amountController.text = _amount.toString();
      _descriptionController.text = _description;
      _dateController.text = DateFormat.yMMMd().format(_nextRunDate);
    } else {
      _dateController.text = DateFormat.yMMMd().format(_nextRunDate);
    }

    // Check if data is loaded, if not, load it
    // Assuming Blocs are provided by parent
    if (context.read<AccountBloc>().state is! AccountsLoaded) {
      context
          .read<AccountBloc>()
          .add(GetUserAccountsEvent(userId: widget.userId));
    }
    if (context.read<CategoryBloc>().state is! CategoriesLoaded) {
      context
          .read<CategoryBloc>()
          .add(GetUserCategoriesEvent(userId: widget.userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTransaction == null
            ? 'Nueva Recurrencia'
            : 'Editar Recurrencia'),
      ),
      body: BlocListener<RecurringBloc, RecurringState>(
        listener: (context, state) {
          if (state.status == RecurringStatus.success) {
            Navigator.pop(context);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Toggle Type
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                        value: 'expense',
                        label: Text('Gasto'),
                        icon: Icon(Icons.arrow_upward)),
                    ButtonSegment(
                        value: 'income',
                        label: Text('Ingreso'),
                        icon: Icon(Icons.arrow_downward)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() {
                      _type = newSelection.first;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // Amount
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Monto',
                    prefixText: '\$',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa el monto';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Monto inválido';
                    }
                    return null;
                  },
                  onSaved: (value) => _amount = double.parse(value!),
                ),
                const SizedBox(height: 16),

                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                    hintText: 'Ej. Alquiler, Netflix, Salario',
                  ),
                  onSaved: (value) => _description = value ?? '',
                ),
                const SizedBox(height: 16),

                // Account Selector
                BlocBuilder<AccountBloc, AccountState>(
                  builder: (context, state) {
                    List<AccountEntity> accounts = [];
                    if (state is AccountsLoaded) {
                      accounts = state.accounts;
                      if (_startAccountId == null && accounts.isNotEmpty) {
                        _startAccountId = accounts.first.id;
                      }
                    }
                    return DropdownButtonFormField<int>(
                      initialValue: _startAccountId,
                      decoration: const InputDecoration(
                        labelText: 'Cuenta',
                        border: OutlineInputBorder(),
                      ),
                      items: accounts.map((account) {
                        return DropdownMenuItem(
                          value: account.id,
                          child: Text(account.name),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _startAccountId = val),
                      validator: (val) =>
                          val == null ? 'Selecciona una cuenta' : null,
                    );
                  },
                ),
                const SizedBox(height: 16),

                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    CategoryEntity? selectedCategory;

                    if (state is CategoriesLoaded) {
                      if (_categoryId != null) {
                        try {
                          selectedCategory = state.categories
                              .firstWhere((c) => c.id == _categoryId);
                        } catch (_) {}
                      }

                      return FormField<int>(
                        initialValue: _categoryId,
                        validator: (value) {
                          if (_categoryId == null) {
                            return 'Selecciona categoría';
                          }
                          return null;
                        },
                        builder: (FormFieldState<int> field) {
                          return InkWell(
                            onTap: () {
                              final allCats = state.categories
                                  .where((c) => c.type == _type)
                                  .toList();

                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                ),
                                builder: (ctx) =>
                                    RecurrenceCategorySelectorSheet(
                                  categories: allCats,
                                  onSelected: (cat) {
                                    setState(() {
                                      _categoryId = cat.id;
                                      field.didChange(
                                          cat.id); // Update form field state
                                    });
                                    Navigator.pop(ctx);
                                  },
                                ),
                              );
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Categoría',
                                border: const OutlineInputBorder(),
                                suffixIcon: const Icon(Icons.arrow_drop_down),
                                errorText:
                                    field.errorText, // Display validation error
                              ),
                              child: Row(
                                children: [
                                  if (selectedCategory != null) ...[
                                    Container(
                                        width: 24,
                                        height: 24,
                                        margin: const EdgeInsets.only(right: 8),
                                        child: Center(
                                            child: Text(selectedCategory.icon ??
                                                '📁'))),
                                  ],
                                  Text(
                                    selectedCategory?.name ??
                                        'Seleccionar categoría',
                                    style: TextStyle(
                                        color: selectedCategory == null
                                            ? Colors.grey
                                            : null),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 16),

                // Frequency Dropdown
                DropdownButtonFormField<Frequency>(
                  initialValue: _frequency,
                  decoration: const InputDecoration(
                    labelText: 'Frecuencia',
                    border: OutlineInputBorder(),
                  ),
                  items: Frequency.values.map((f) {
                    String label = '';
                    switch (f) {
                      case Frequency.daily:
                        label = 'Diario';
                        break;
                      case Frequency.weekly:
                        label = 'Semanal';
                        break;
                      case Frequency.biweekly:
                        label = 'Quincenal';
                        break;
                      case Frequency.monthly:
                        label = 'Mensual';
                        break;
                      case Frequency.quarterly:
                        label = 'Trimestral';
                        break;
                      case Frequency.yearly:
                        label = 'Anual';
                        break;
                    }
                    return DropdownMenuItem(value: f, child: Text(label));
                  }).toList(),
                  onChanged: (val) => setState(() => _frequency = val!),
                ),
                const SizedBox(height: 16),

                // Start Date Picker
                TextFormField(
                  controller: _dateController,
                  decoration: const InputDecoration(
                    labelText: 'Próxima Fecha de Pago',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _nextRunDate,
                      firstDate: DateTime.now().subtract(
                          const Duration(days: 1)), // Allow today or future
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() {
                        _nextRunDate = picked;
                        _dateController.text =
                            DateFormat.yMMMd().format(picked);
                      });
                    }
                  },
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveOrder,
                    child: Text(widget.existingTransaction == null
                        ? 'Crear Recurrencia'
                        : 'Guardar Cambios'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveOrder() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final transaction = RecurringTransactionEntity(
        id: widget.existingTransaction?.id,
        userId: widget.userId,
        accountId: _startAccountId!,
        categoryId: _categoryId,
        type: _type,
        amount: _amount,
        description: _description.isEmpty ? null : _description,
        frequency: _frequency,
        startDate: widget.existingTransaction?.startDate ??
            DateTime.now(), // Preserve orig start
        nextRunDate: _nextRunDate,
        createdAt: widget.existingTransaction?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.existingTransaction == null) {
        context.read<RecurringBloc>().add(CreateRecurringEvent(transaction));
      } else {
        context.read<RecurringBloc>().add(UpdateRecurringEvent(transaction));
      }
    }
  }
}
