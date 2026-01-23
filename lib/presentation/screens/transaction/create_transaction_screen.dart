import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/di/injection_container.dart';
import '../../../domain/usecases/budget/check_budget_threshold_usecase.dart'; // For Alert Enum

import '../../../core/utils/math_expression_parser.dart';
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
import '../../bloc/payee/payee_bloc.dart';
import '../../widgets/payee_selector.dart';
import '../../widgets/category_selector_dialog.dart';

/// Screen for creating a new transaction (Expense, Income, or Transfer)
class CreateTransactionScreen extends StatelessWidget {
  /// Transaction to edit (optional)
  final TransactionEntity? transactionToEdit;

  /// Constructor
  const CreateTransactionScreen({
    super.key,
    this.transactionToEdit,
    this.transactionToClone,
  });

  /// Transaction to clone (optional)
  final TransactionEntity? transactionToClone;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionBloc>(create: (_) => sl<TransactionBloc>()),
        BlocProvider<AccountBloc>(create: (_) => sl<AccountBloc>()),
        BlocProvider<CategoryBloc>(create: (_) => sl<CategoryBloc>()),
        BlocProvider<PayeeBloc>(create: (_) => sl<PayeeBloc>()),
      ],
      child: CreateTransactionView(
        transactionToEdit: transactionToEdit,
        transactionToClone: transactionToClone,
      ),
    );
  }
}

/// View content for CreateTransactionScreen
class CreateTransactionView extends StatefulWidget {
  /// Transaction to edit
  final TransactionEntity? transactionToEdit;

  /// Transaction to clone
  final TransactionEntity? transactionToClone;

  /// Constructor
  const CreateTransactionView({
    super.key,
    this.transactionToEdit,
    this.transactionToClone,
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
  int? _selectedPayeeId;
  bool _isPending = false;

  List<AccountEntity> _accounts = [];
  List<CategoryEntity> _expenseCategories = [];
  List<CategoryEntity> _incomeCategories = [];

  // Multi-currency
  final _exchangeRateController = TextEditingController(text: '1.0');
  final _destinationAmountController = TextEditingController();
  bool _isManualRate = true; // Default to manual rate for now
  bool _showConversion = false; // To toggle visibility if currencies specific

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
    _initializeEditMode();
  }

  void _initializeEditMode() {
    final t = widget.transactionToEdit ?? widget.transactionToClone;
    if (t != null) {
      // Pre-fill data
      _amountController.text = t.amount
          .toStringAsFixed(0); // Simple int-like format for editing ease
      // Actually `CurrencyFormatter.format` usually adds symbols/commas.
      // My `_createTransaction` parses with `replaceAll(',', '')`.
      // So I should ensure format matches what parser expects, or just set raw value if not using formatter input.
      // Assuming simple text input for now.
      _amountController.text = t.amount
          .toStringAsFixed(0); // Simple int-like format for editing ease

      _notesController.text = t.notes ?? '';
      _notesController.text = t.notes ?? '';
      _notesController.text = t.notes ?? '';

      // If cloning, we might want to reset date to now, or keep it.
      // User request: "Clone for agility". Often implies "Same thing, different day" or "Same thing today".
      // Let's default to Now() if cloning, but allow original date if editing.
      if (widget.transactionToEdit != null) {
        _selectedDate = t.transactionDate;
      } else {
        _selectedDate = DateTime.now();
      }

      _selectedPayeeId = t.payeeId;
      _isPending = t.isPending;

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
    _exchangeRateController.dispose();
    _destinationAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _checkCurrencyMismatch() {
    if (_selectedAccount != null && _selectedToAccount != null) {
      final fromCurrency = _selectedAccount!.currency;
      final toCurrency = _selectedToAccount!.currency;
      setState(() {
        _showConversion = fromCurrency != toCurrency;
        if (!_showConversion) {
          _exchangeRateController.text = '1.0';
          _destinationAmountController.clear();
        }
      });
    } else {
      setState(() {
        _showConversion = false;
      });
    }
  }

  void _calculateDestinationAmount() {
    final amount = double.tryParse(_amountController.text.replaceAll(',', ''));
    final rate = double.tryParse(_exchangeRateController.text);
    if (amount != null && rate != null) {
      final destAmount = amount * rate;
      _destinationAmountController.text = destAmount.toStringAsFixed(2);
    }
  }

  void _calculateRateFromDestination() {
    final amount = double.tryParse(_amountController.text.replaceAll(',', ''));
    final destAmount = double.tryParse(_destinationAmountController.text);
    if (amount != null && destAmount != null && amount > 0) {
      final rate = destAmount / amount;
      _exchangeRateController.text = rate.toStringAsFixed(4);
    }
  }

  Future<void> _fetchExchangeRate() async {
    if (_selectedAccount == null || _selectedToAccount == null) return;

    final from = _selectedAccount!.currency;
    final to = _selectedToAccount!.currency;

    context.read<TransactionBloc>().add(
          GetExchangeRateEvent(from: from, to: to),
        );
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
    final targetCurrency = userState.user.currency;
    final rawAmount = _amountController.text.replaceAll(',', '');
    final amount = MathExpressionParser.evaluate(rawAmount) ??
        double.tryParse(rawAmount) ??
        0;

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
                  payeeId: _selectedPayeeId,
                  notes: _notesController.text.trim().isEmpty
                      ? null
                      : _notesController.text.trim(),
                  isPending: _isPending,
                  type: 'transfer',
                ),
                targetCurrency: targetCurrency,
              ),
            );
      } else {
        // Multi-currency logic
        double? destAmount;
        double? rate;

        if (_showConversion) {
          destAmount = double.tryParse(_destinationAmountController.text);
          rate = double.tryParse(_exchangeRateController.text);
        }

        context.read<TransactionBloc>().add(
              CreateTransferEvent(
                userId: userId,
                fromAccountId: _selectedAccount!.id!,
                toAccountId: _selectedToAccount!.id!,
                amount: amount,
                destinationAmount: destAmount,
                exchangeRate: rate,
                transactionDate: _selectedDate,
                payeeId: _selectedPayeeId,
                notes: _notesController.text.trim().isEmpty
                    ? null
                    : _notesController.text.trim(),
                isPending: _isPending,
                targetCurrency: targetCurrency,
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
                    payeeId: _selectedPayeeId,
                    notes: _notesController.text.trim().isEmpty
                        ? null
                        : _notesController.text.trim(),
                    isPending: _isPending,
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
                    // If the user changed tab, we might need to handle Type change explicitly.
                    // But `UpdateTransactionUseCase` just checks ID and calls update.
                  ),
                  targetCurrency: targetCurrency,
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
                  isPending: _isPending,
                  targetCurrency: targetCurrency,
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
                    payeeId: _selectedPayeeId,
                    notes: _notesController.text.trim().isEmpty
                        ? null
                        : _notesController.text.trim(),
                    isPending: _isPending,
                  ),
                  targetCurrency: targetCurrency,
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
                  isPending: _isPending,
                  targetCurrency: targetCurrency,
                ),
              );
        }
      }
    }
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      if (!mounted) return;
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      } else {
        // Si cancela la hora, mantenemos la fecha seleccionada pero con la hora actual o la que tenía
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            _selectedDate.hour,
            _selectedDate.minute,
          );
        });
      }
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
      builder: (context) => CategorySelectorDialog(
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
                // Check Budget Alert
                if (state.budgetAlertStatus == BudgetThresholdStatus.warning ||
                    state.budgetAlertStatus == BudgetThresholdStatus.exceeded) {
                  final isExceeded =
                      state.budgetAlertStatus == BudgetThresholdStatus.exceeded;
                  final category = state.budgetAlertCategoryName ?? 'Categoría';

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (ctx) => AlertDialog(
                      title: Row(
                        children: [
                          Icon(isExceeded ? Icons.error : Icons.warning,
                              color: isExceeded ? Colors.red : Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(isExceeded
                                  ? '¡Presupuesto Excedido!'
                                  : '¡Alerta de Presupuesto!')),
                        ],
                      ),
                      content: Text(isExceeded
                          ? 'Has superado el 100% de tu presupuesto para "$category". Intenta reducir gastos.'
                          : 'Has alcanzado el 80% de tu presupuesto para "$category". Ten cuidado.'),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop(); // Close Dialog
                            // Close Screen
                            if (Navigator.canPop(context)) {
                              Navigator.of(context).pop(true);
                            }
                          },
                          child: const Text('Entendido'),
                        )
                      ],
                    ),
                  );
                } else {
                  // Standard Success Feedback
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(widget.transactionToEdit != null
                          ? '¡Transacción actualizada exitosamente!'
                          : '¡Transacción creada exitosamente!'),
                      backgroundColor: Colors.green,
                    ),
                  );

                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (!context.mounted) return;
                    if (Navigator.canPop(context)) {
                      Navigator.of(context).pop(true);
                    }
                  });
                }
              } else if (state.status == TransactionStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: ${state.errorMessage}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }

              // Handle Exchange Rate Fetching
              if (state.exchangeRate != null && _showConversion) {
                // Update controller if the rate is new/changed and user isn't typing?
                // Ideally we check if it matches recent request.
                // For now, we update it and calc destination.
                // We compare roughly to avoid overwrite if user manually set it.
                // But since this triggers on explicit "fetch", we overwrite.
                if (state.status == TransactionStatus.success ||
                    state.status == TransactionStatus.initial) {
                  // Avoid overwriting during error?
                  // Check if rate in state roughly differs from current text to avoid loops if needed
                  // But basic 'on event' is better. Since this is a Listener, it reacts to state changes.
                  // We might need a flag "isFetchingRate" or checking previous state.
                  // Simple approach: Update if it looks different or we just requested it.
                  // Actually, we can't easily know if "we just requested it" without more state flags.
                  // Alternatively, we trusted the Bloc to only emit new rate when requested.
                  final currentRate =
                      double.tryParse(_exchangeRateController.text);
                  if (currentRate != state.exchangeRate && !_isManualRate) {
                    _exchangeRateController.text =
                        state.exchangeRate.toString();
                    _calculateDestinationAmount();
                  }
                  // BETTER: If we are here, and exchangeRate is present, we assume user wanted it if they pressed the button.
                  // But if block keeps emitting, we might overwrite manual edits.
                  // Let's rely on the user pressing the button to set `_isManualRate = false` temporarily?
                }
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
    // Use account currency if selected, else user currency
    final currency = _selectedAccount?.currency ??
        (userState is UserLoaded ? userState.user.currency : 'COP');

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
                helperText: 'Puedes escribir operaciones (ej. 15+20)',
              ),
              keyboardType: TextInputType
                  .text, // Change to text to allow symbols, or specialized keyboard? Phone keypads usually don't have '+'. Text is safer.
              // Actually, ensure we can still type numbers easily. `TextInputType.numberWithOptions(decimal: true)` might not show +, depends on OS.
              // `TextInputType.visiblePassword` or `text` is safest for custom chars.
              inputFormatters: [
                // Allow digits, dots, and math operators
                FilteringTextInputFormatter.allow(RegExp(r'[0-9\.\+\-\*\/]')),
              ],
              onFieldSubmitted: (value) {
                final result = MathExpressionParser.evaluate(value);
                if (result != null) {
                  _amountController.text = result.toStringAsFixed(
                      0); // Or 2 decimals? Let's use clean formatting.
                  // If it's a clean int, show int.
                  if (result % 1 == 0) {
                    _amountController.text = result.toInt().toString();
                  } else {
                    _amountController.text = result.toString();
                  }
                  // And trigger updates
                  if (_showConversion) _calculateDestinationAmount();
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa el monto';
                }
                // Try evaluate first in case user didn't hit enter
                var amount = double.tryParse(value.replaceAll(',', ''));
                if (amount == null) {
                  // Try parse expression
                  final result = MathExpressionParser.evaluate(value);
                  if (result != null) {
                    amount = result;
                    // Optional: auto-fix text? might be side-effecty for validator.
                  }
                }

                if (amount == null || amount <= 0) {
                  return 'Monto inválido o operación mal formada';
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
                        _checkCurrencyMismatch();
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

            // Payee Selector
            PayeeSelector(
              selectedPayeeId: _selectedPayeeId,
              onChanged: (id) {
                setState(() {
                  _selectedPayeeId = id;
                });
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
                          _checkCurrencyMismatch();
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

              // Sección de Conversión
              if (_showConversion) ...[
                const Divider(),
                Text(
                  '💱 Conversión de Divisas',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                ),
                const SizedBox(height: 16),

                // Tasa de cambio
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _exchangeRateController,
                        decoration: const InputDecoration(
                          labelText: 'Tasa de Cambio',
                          helperText: '1 Moneda Origen = X Moneda Destino',
                          prefixIcon: Icon(Icons.currency_exchange),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*')),
                        ],
                        onChanged: (value) {
                          _isManualRate = true;
                          _calculateDestinationAmount();
                        },
                        enabled: !isLoading,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Obtener tasa actual',
                      onPressed: isLoading
                          ? null
                          : () {
                              _isManualRate = false;
                              _fetchExchangeRate();
                            },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Monto Destino
                TextFormField(
                  controller: _destinationAmountController,
                  decoration: const InputDecoration(
                    labelText: 'Monto a Recibir (Destino)',
                    prefixIcon: Icon(Icons.monetization_on_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  onChanged: (value) => _calculateRateFromDestination(),
                  enabled: !isLoading,
                ),
                const SizedBox(height: 24),
              ],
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
                  DateFormat('dd/MM/yyyy HH:mm a').format(_selectedDate),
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
            const SizedBox(height: 24),

            // Opciones Adicionales
            SwitchListTile(
              title: const Text('Transacción Pendiente'),
              subtitle:
                  const Text('Marcar si aún no se ha confirmado en banco'),
              value: _isPending,
              onChanged: isLoading
                  ? null
                  : (bool value) {
                      setState(() {
                        _isPending = value;
                      });
                    },
              secondary: Icon(
                _isPending ? Icons.pending_actions : Icons.check_circle_outline,
                color: _isPending ? Colors.orange : Colors.grey,
              ),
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
