import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/entities/account_entity.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../bloc/transaction/transaction_bloc.dart';
import '../../bloc/transaction/transaction_state.dart';
import '../../bloc/transaction/transaction_event.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_state.dart';
import '../../bloc/account/account_event.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_state.dart';
import '../../bloc/category/category_event.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';

/// Screen for creating a new transaction (Expense, Income, or Transfer)
class CreateTransactionScreen extends StatelessWidget {
  /// Transaction to edit (optional)
  final TransactionEntity? transactionToEdit;

  /// Constructor
  const CreateTransactionScreen({
    super.key,
    this.transactionToEdit,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TransactionBloc>()),
        BlocProvider(create: (_) => sl<AccountBloc>()),
        BlocProvider(create: (_) => sl<CategoryBloc>()),
      ],
      child: CreateTransactionView(transactionToEdit: transactionToEdit),
    );
  }
}

/// View content for CreateTransactionScreen
class CreateTransactionView extends StatefulWidget {
  /// Transaction to edit
  final TransactionEntity? transactionToEdit;

  /// Constructor
  const CreateTransactionView({
    super.key,
    this.transactionToEdit,
  });

  @override
  State<CreateTransactionView> createState() => _CreateTransactionViewState();
}

class _CreateTransactionViewState extends State<CreateTransactionView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  AccountEntity? _selectedAccount;
  AccountEntity? _selectedToAccount; // Para transferencias
  CategoryEntity? _selectedCategory;
  CategoryEntity? _selectedSubcategory;
  DateTime _selectedDate = DateTime.now();

  List<AccountEntity> _accounts = [];
  List<CategoryEntity> _expenseCategories = [];
  List<CategoryEntity> _incomeCategories = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
    _initializeEditMode();
  }

  void _initializeEditMode() {
    if (widget.transactionToEdit != null) {
      final t = widget.transactionToEdit!;
      _amountController.text = CurrencyFormatter.format(
          t.amount); // Needs unformatted for parsing logic or handle format
      // Actually `CurrencyFormatter.format` usually adds symbols/commas.
      // My `_createTransaction` parses with `replaceAll(',', '')`.
      // So I should ensure format matches what parser expects, or just set raw value if not using formatter input.
      // Assuming simple text input for now.
      _amountController.text = t.amount
          .toStringAsFixed(0); // Simple int-like format for editing ease

      _notesController.text = t.notes ?? '';
      _selectedDate = t.transactionDate;

      // Set initial tab
      int tabIndex = 0;
      if (t.type == 'income') tabIndex = 1;
      if (t.type == 'transfer') tabIndex = 2;
      _tabController.index = tabIndex;

      // Accounts and Categories will be set in BlocListeners when data loads
    }
  }

  void _loadData() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      final userId = userState.user.id!;
      context.read<AccountBloc>().add(
            GetUserAccountsEvent(userId: userId),
          );
      context.read<CategoryBloc>().add(
            GetUserCategoriesEvent(userId: userId),
          );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get _transactionType {
    switch (_tabController.index) {
      case 0:
        return 'expense';
      case 1:
        return 'income';
      case 2:
        return 'transfer';
      default:
        return 'expense';
    }
  }

  void _createTransaction() {
    if (!_formKeys[_tabController.index].currentState!.validate()) return;

    if (_selectedAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una cuenta'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final userState = context.read<UserBloc>().state;
    if (userState is! UserLoaded) return;

    final userId = userState.user.id!;
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

    if (_transactionType == 'transfer') {
      if (_selectedToAccount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona la cuenta destino'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (widget.transactionToEdit != null) {
        // Update Transfer
        context.read<TransactionBloc>().add(
              UpdateTransactionEvent(
                widget.transactionToEdit!.copyWith(
                  amount: amount,
                  transactionDate: _selectedDate,
                  accountId: _selectedAccount!.id!, // fromAccount
                  // toAccountId needs to be mapped to entity field.
                  // TransactionEntity has `toAccountId` and `fromAccountId`?
                  // Let's check `TransactionEntity`.
                  // It has `fromAccountId` and `toAccountId` for transfers.
                  // `accountId` usually stores `fromAccountId` for consistency in query?
                  // In `CreateTransferUseCase`, we set `accountId` = `fromAccountId`.
                  // So here `accountId` is `fromAccount`.
                  // We also need to set `toAccountId`.
                  toAccountId: _selectedToAccount!.id!,
                  notes: _notesController.text.trim().isEmpty
                      ? null
                      : _notesController.text.trim(),
                  type: 'transfer',
                ),
              ),
            );
      } else {
        context.read<TransactionBloc>().add(
              CreateTransferEvent(
                userId: userId,
                fromAccountId: _selectedAccount!.id!,
                toAccountId: _selectedToAccount!.id!,
                amount: amount,
                transactionDate: _selectedDate,
                notes: _notesController.text.trim().isEmpty
                    ? null
                    : _notesController.text.trim(),
              ),
            );
      }
    } else {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona una categoría'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Usar subcategoría si está seleccionada, sino usar categoría principal
      final categoryId = _selectedSubcategory?.id ?? _selectedCategory!.id!;

      if (_transactionType == 'expense') {
        if (widget.transactionToEdit != null) {
          // Update Logic
          context.read<TransactionBloc>().add(
                UpdateTransactionEvent(
                  widget.transactionToEdit!.copyWith(
                    amount: amount,
                    transactionDate: _selectedDate,
                    accountId: _selectedAccount!.id!,
                    categoryId: categoryId,
                    notes: _notesController.text.trim().isEmpty
                        ? null
                        : _notesController.text.trim(),
                    // Keep other fields or update accordingly?
                    // We should technically support updating everything.
                    // But `copyWith` merges.
                    type:
                        'expense', // Ensure type is correct if we switched tabs?
                    // Wait, if we switch tabs from expense to income, we are creating a NEW logic?
                    // Or are we suppressing tab change in Edit Mode?
                    // Usually Edit Mode locks the type or we handle conversion.
                    // For simplicity, let's assume we update the fields we have.
                    // If the user changed tab, we might need to handle Type change explicitly.
                    // But `UpdateTransactionUseCase` just checks ID and calls update.
                  ),
                ),
              );
        } else {
          // Create Logic
          context.read<TransactionBloc>().add(
                CreateExpenseEvent(
                  userId: userId,
                  accountId: _selectedAccount!.id!,
                  categoryId: categoryId,
                  amount: amount,
                  transactionDate: _selectedDate,
                  notes: _notesController.text.trim().isEmpty
                      ? null
                      : _notesController.text.trim(),
                ),
              );
        }
      } else {
        if (widget.transactionToEdit != null) {
          // Update Income
          context.read<TransactionBloc>().add(
                UpdateTransactionEvent(
                  widget.transactionToEdit!.copyWith(
                    amount: amount,
                    transactionDate: _selectedDate,
                    accountId: _selectedAccount!.id!,
                    categoryId: categoryId,
                    notes: _notesController.text.trim().isEmpty
                        ? null
                        : _notesController.text.trim(),
                    type: 'income',
                  ),
                ),
              );
        } else {
          context.read<TransactionBloc>().add(
                CreateIncomeEvent(
                  userId: userId,
                  accountId: _selectedAccount!.id!,
                  categoryId: categoryId,
                  amount: amount,
                  transactionDate: _selectedDate,
                  notes: _notesController.text.trim().isEmpty
                      ? null
                      : _notesController.text.trim(),
                ),
              );
        }
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectCategory() async {
    final categories =
        _transactionType == 'expense' ? _expenseCategories : _incomeCategories;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay categorías disponibles'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final selected = await showDialog<CategoryEntity>(
      context: context,
      builder: (context) => _CategorySelectorDialog(
        categories: categories,
        allCategories: _transactionType == 'expense'
            ? _expenseCategories
            : _incomeCategories,
        selectedId: _selectedSubcategory?.id ?? _selectedCategory?.id,
      ),
    );

    if (selected != null) {
      setState(() {
        if (selected.parentId == null) {
          // Es categoría principal
          _selectedCategory = selected;
          _selectedSubcategory = null;
        } else {
          // Es subcategoría
          _selectedSubcategory = selected;
          // Encontrar la categoría padre
          final parent = (_transactionType == 'expense'
                  ? _expenseCategories
                  : _incomeCategories)
              .firstWhere((c) => c.id == selected.parentId);
          _selectedCategory = parent;
        }
      });
    }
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transactionToEdit != null
            ? 'Editar Transacción'
            : 'Nueva Transacción'),
        bottom: TabBar(
          controller: _tabController,
          // Disable tab switching in edit mode to prevent type conversion issues for now?
          // Or allow it. If allowed, we must ensure validation works.
          onTap: widget.transactionToEdit != null
              ? (index) {
                  // Optional: Prevent switching if we don't want to handle type change complexity
                  // _tabController.index = initialIndex;
                  // But let's allow it for now, user might want to fix a typo in type.
                  // We need to clear categories if switching type.
                  setState(() {
                    _selectedCategory = null;
                    _selectedSubcategory = null;
                  });
                }
              : (_) {
                  setState(() {
                    _selectedCategory = null;
                    _selectedSubcategory = null;
                  });
                },
          tabs: const [
            Tab(text: 'Gasto', icon: Icon(Icons.trending_down)),
            Tab(text: 'Ingreso', icon: Icon(Icons.trending_up)),
            Tab(text: 'Transferencia', icon: Icon(Icons.sync_alt)),
          ],
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<AccountBloc, AccountState>(
            listener: (context, state) {
              if (state is AccountsLoaded) {
                setState(() {
                  _accounts = state.accounts.where((a) => a.isActive).toList();

                  // Pre-select account in Edit Mode
                  if (widget.transactionToEdit != null &&
                      _selectedAccount == null) {
                    try {
                      final t = widget.transactionToEdit!;
                      _selectedAccount =
                          _accounts.firstWhere((a) => a.id == t.accountId);
                      if (t.type == 'transfer' && t.toAccountId != null) {
                        _selectedToAccount =
                            _accounts.firstWhere((a) => a.id == t.toAccountId);
                      }
                    } catch (_) {}
                  }
                });
              }
            },
          ),
          BlocListener<CategoryBloc, CategoryState>(
            listener: (context, state) {
              if (state is CategoriesLoaded) {
                setState(() {
                  _expenseCategories = state.categories
                      .where((c) => c.type == 'expense' && c.isActive)
                      .toList();
                  _incomeCategories = state.categories
                      .where((c) => c.type == 'income' && c.isActive)
                      .toList();

                  // Pre-select category in Edit Mode
                  if (widget.transactionToEdit != null &&
                      _selectedCategory == null) {
                    try {
                      final t = widget.transactionToEdit!;
                      if (t.categoryId != null) {
                        // Find category (it might be a subcategory)
                        final allCats =
                            state.categories; // We need all cats to search
                        final target =
                            allCats.firstWhere((c) => c.id == t.categoryId);

                        if (target.parentId == null) {
                          // Is parent
                          _selectedCategory = target;
                        } else {
                          // Is subcategory
                          _selectedSubcategory = target;
                          _selectedCategory = allCats
                              .firstWhere((c) => c.id == target.parentId);
                        }
                      }
                    } catch (_) {}
                  }
                });
              }
            },
          ),
          BlocListener<TransactionBloc, TransactionState>(
            listener: (context, state) {
              if (state is TransactionUpdated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('¡Transacción actualizada exitosamente!'),
                    backgroundColor: Colors.green,
                  ),
                );
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (!context.mounted) return;
                  if (Navigator.canPop(context)) {
                    Navigator.of(context).pop(true);
                  }
                });
              } else if (state.status == TransactionStatus.success &&
                  state.lastCreatedTransaction != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(widget.transactionToEdit != null
                        ? '¡Transacción actualizada exitosamente!'
                        : '¡Transacción creada exitosamente!'),
                    backgroundColor: Colors.green,
                  ),
                );

                // If it was an update, we should also emit state to update details screen?
                // The Bloc already emits TransactionUpdated.
                // We handle navigation pop here.

                Future.delayed(const Duration(milliseconds: 500), () {
                  // Verificamos mounted nuevamente por si acaso
                  if (!context.mounted) return;
                  if (Navigator.canPop(context)) {
                    Navigator.of(context).pop(true);
                  }
                });
              } else if (state.status == TransactionStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: ${state.errorMessage}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<TransactionBloc, TransactionState>(
          builder: (context, state) {
            final isLoading = state.status == TransactionStatus.loading;

            return TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionForm(isLoading, 'expense'),
                _buildTransactionForm(isLoading, 'income'),
                _buildTransactionForm(isLoading, 'transfer'),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTransactionForm(bool isLoading, String type) {
    final userState = context.read<UserBloc>().state;
    final currency = userState is UserLoaded ? userState.user.currency : 'COP';

    int keyIndex = 0;
    if (type == 'expense') keyIndex = 0;
    if (type == 'income') keyIndex = 1;
    if (type == 'transfer') keyIndex = 2;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKeys[keyIndex],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Monto
            Text(
              '💵 Monto',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Monto',
                hintText: '0',
                prefixIcon: const Icon(Icons.attach_money),
                suffixText: currency,
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa el monto';
                }
                final amount = double.tryParse(value.replaceAll(',', ''));
                if (amount == null || amount <= 0) {
                  return 'El monto debe ser mayor a 0';
                }
                return null;
              },
              enabled: !isLoading,
            ),
            const SizedBox(height: 24),

            // Cuenta
            Text(
              '🏦 ${type == 'transfer' ? 'Cuenta Origen' : 'Cuenta'}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AccountEntity>(
              // ignore: deprecated_member_use
              value: _selectedAccount,
              decoration: const InputDecoration(
                labelText: 'Selecciona una cuenta',
                prefixIcon: Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(),
              ),
              items: _accounts.map((account) {
                return DropdownMenuItem(
                  value: account,
                  child: Text(account.name),
                );
              }).toList(),
              onChanged: isLoading
                  ? null
                  : (value) {
                      setState(() {
                        _selectedAccount = value;
                      });
                    },
              validator: (value) {
                if (value == null) {
                  return 'Por favor selecciona una cuenta';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Cuenta destino (solo transferencias)
            if (type == 'transfer') ...[
              Text(
                '🏦 Cuenta Destino',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AccountEntity>(
                // ignore: deprecated_member_use
                value: _selectedToAccount,
                decoration: const InputDecoration(
                  labelText: 'Selecciona cuenta destino',
                  prefixIcon: Icon(Icons.account_balance),
                  border: OutlineInputBorder(),
                ),
                items: _accounts
                    .where((a) => a.id != _selectedAccount?.id)
                    .map((account) {
                  return DropdownMenuItem(
                    value: account,
                    child: Text(account.name),
                  );
                }).toList(),
                onChanged: isLoading
                    ? null
                    : (value) {
                        setState(() {
                          _selectedToAccount = value;
                        });
                      },
                validator: (value) {
                  if (value == null) {
                    return 'Por favor selecciona la cuenta destino';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
            ],

            // Categoría (no transferencias)
            if (type != 'transfer') ...[
              Text(
                '📂 Categoría',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: isLoading ? null : _selectCategory,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Selecciona una categoría',
                    prefixIcon: Icon(Icons.category),
                    border: OutlineInputBorder(),
                  ),
                  child: _selectedCategory == null
                      ? const Text('Toca para seleccionar')
                      : Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _hexToColor(_selectedCategory?.color)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  _selectedCategory?.icon ?? '?',
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedCategory!.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (_selectedSubcategory != null)
                                    Text(
                                      '${_selectedSubcategory!.icon} ${_selectedSubcategory!.name}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Fecha
            Text(
              '📅 Fecha',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: isLoading ? null : _selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha de la transacción',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  DateFormat('dd/MM/yyyy').format(_selectedDate),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Notas
            Text(
              '📝 Notas (Opcional)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas',
                hintText: 'Ej: Compra en supermercado',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              enabled: !isLoading,
            ),
            const SizedBox(height: 32),

            // Botón crear
            ElevatedButton(
              onPressed: isLoading ? null : _createTransaction,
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
                      widget.transactionToEdit != null
                          ? 'ACTUALIZAR TRANSACCIÓN'
                          : 'CREAR TRANSACCIÓN',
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
  }
}

class _CategorySelectorDialog extends StatefulWidget {
  final List<CategoryEntity> categories;
  final List<CategoryEntity> allCategories;
  final int? selectedId;

  const _CategorySelectorDialog({
    required this.categories,
    required this.allCategories,
    this.selectedId,
  });

  @override
  State<_CategorySelectorDialog> createState() =>
      _CategorySelectorDialogState();
}

class _CategorySelectorDialogState extends State<_CategorySelectorDialog> {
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
      } else {
        // Si es una categoría padre con subcategorías, la expandimos también
        // solo si el usuario quiere ver qué hay dentro, pero mejor solo expandir si es hijo.
        // Opcional: expandir si es padre y se seleccionó explícitamente.
        // Por ahora, solo expandimos padres de hijos seleccionados.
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
    final parentCategories =
        widget.categories.where((c) => c.parentId == null).toList();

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
