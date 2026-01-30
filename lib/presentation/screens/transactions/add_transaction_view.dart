import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../bloc/transactions/transaction_bloc.dart';
import '../../bloc/transactions/transaction_event.dart';
import '../../bloc/transactions/transaction_state.dart';
import '../../bloc/dashboard/dashboard_bloc.dart';
import '../../bloc/dashboard/dashboard_event.dart';
import '../../bloc/dashboard/dashboard_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../widgets/premium_numeric_keypad.dart';

class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key});

  @override
  State<AddTransactionView> createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  TransactionType _type = TransactionType.expense;
  String _amountString = '0';
  Account? _selectedAccount;
  Account? _selectedToAccount;
  Category? _selectedCategory;
  final TextEditingController _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  void _onDigitPressed(String digit) {
    setState(() {
      if (digit == '.') {
        if (!_amountString.contains('.')) {
          _amountString += '.';
        }
      } else {
        if (_amountString == '0') {
          _amountString = digit;
        } else {
          _amountString += digit;
        }
      }
    });
  }

  void _onDeletePressed() {
    setState(() {
      if (_amountString.length > 1) {
        _amountString = _amountString.substring(0, _amountString.length - 1);
      } else {
        _amountString = '0';
      }
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF6366F1),
              onPrimary: Colors.white,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _save() {
    if (_selectedAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona una cuenta')),
      );
      return;
    }

    if (_type == TransactionType.transfer && _selectedToAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una cuenta destino')),
      );
      return;
    }

    if (_type == TransactionType.transfer &&
        _selectedAccount?.id == _selectedToAccount?.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las cuentas deben ser diferentes')),
      );
      return;
    }

    final amount = double.tryParse(_amountString) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El monto debe ser mayor a 0')),
      );
      return;
    }

    final dashboardState = context.read<DashboardBloc>().state;
    if (dashboardState is DashboardLoaded) {
      final transaction = Transaction(
        id: const Uuid().v4(),
        userId: dashboardState.user.id,
        accountId: _selectedAccount!.id,
        amount: amount,
        type: _type,
        categoryId: _selectedCategory?.id,
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        toAccountId: _selectedToAccount?.id,
      );

      context.read<TransactionBloc>().add(
        CreateTransaction(
          transaction: transaction,
          currentAccountBalance: _selectedAccount!.balance,
          destinationAccountBalance: _selectedToAccount?.balance,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionOperationSuccess) {
          context.read<DashboardBloc>().add(LoadDashboardData());
          Navigator.pop(context);
        } else if (state is TransactionError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Nueva Transacción',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: _selectDate,
              icon: const Icon(Icons.calendar_month_outlined),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        _buildTypeSelector(),
                        const SizedBox(height: 32),
                        _buildAmountDisplay(),
                        const SizedBox(height: 48),
                        _buildSelectors(),
                        const SizedBox(height: 24),
                        _buildNoteField(),
                      ],
                    ),
                  ),
                ),
                PremiumNumericKeypad(
                  onDigitPressed: _onDigitPressed,
                  onDeletePressed: _onDeletePressed,
                  onClearPressed: () => setState(() => _amountString = '0'),
                  onDonePressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildTypeTab(TransactionType.expense, 'Gasto', Colors.redAccent),
          _buildTypeTab(TransactionType.income, 'Ingreso', Colors.greenAccent),
          _buildTypeTab(
            TransactionType.transfer,
            'Transfer',
            Colors.blueAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildTypeTab(TransactionType type, String label, Color color) {
    final isSelected = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _type = type;
            _selectedCategory = null;
          });
          context.read<CategoryBloc>().add(
            LoadCategories(
              _type == TransactionType.income
                  ? CategoryType.income
                  : CategoryType.expense,
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? color : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountDisplay() {
    return Column(
      children: [
        const Text(
          'MONTO',
          style: TextStyle(
            color: Colors.grey,
            letterSpacing: 2,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                r'$',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              _amountString,
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectors() {
    return Column(
      children: [
        _buildSelectorTile(
          icon: Icons.account_balance_wallet_outlined,
          label: 'Cuenta',
          value: _selectedAccount?.name ?? 'Seleccionar cuenta',
          onTap: () => _showAccountPicker(isSource: true),
        ),
        if (_type == TransactionType.transfer) ...[
          const SizedBox(height: 16),
          _buildSelectorTile(
            icon: Icons.swap_horiz_rounded,
            label: 'Cuenta Destino',
            value: _selectedToAccount?.name ?? 'Seleccionar destino',
            onTap: () => _showAccountPicker(isSource: false),
          ),
        ],
        if (_type != TransactionType.transfer) ...[
          const SizedBox(height: 16),
          _buildSelectorTile(
            icon: Icons.category_outlined,
            label: 'Categoría',
            value: _selectedCategory?.name ?? 'Seleccionar categoría',
            onTap: _showCategoryPicker,
          ),
        ],
      ],
    );
  }

  Widget _buildSelectorTile({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF6366F1), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteField() {
    return TextField(
      controller: _noteController,
      maxLines: 2,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Añadir nota (opcional)',
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        prefixIcon: const Icon(
          Icons.sticky_note_2_outlined,
          color: Colors.grey,
        ),
      ),
    );
  }

  void _showAccountPicker({required bool isSource}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoaded) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Seleccionar Cuenta',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: state.summary.accounts.length,
                        itemBuilder: (context, index) {
                          final account = state.summary.accounts[index];
                          return ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Color(
                                  int.parse(
                                    account.colorHex?.replaceAll('#', '0xFF') ??
                                        '0xFF6366F1',
                                  ),
                                ).withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.account_balance_wallet,
                                color: Color(
                                  int.parse(
                                    account.colorHex?.replaceAll('#', '0xFF') ??
                                        '0xFF6366F1',
                                  ),
                                ),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              account.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              NumberFormat.currency(
                                symbol: r'$',
                              ).format(account.balance),
                              style: const TextStyle(color: Colors.grey),
                            ),
                            onTap: () {
                              setState(() {
                                if (isSource) {
                                  _selectedAccount = account;
                                } else {
                                  _selectedToAccount = account;
                                }
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        );
      },
    );
  }

  void _showCategoryPicker() {
    context.read<CategoryBloc>().add(
      LoadCategories(
        _type == TransactionType.income
            ? CategoryType.income
            : CategoryType.expense,
      ),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: 800,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  if (state is CategoryLoaded) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Seleccionar Categoría',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Expanded(
                            child: ListView.builder(
                              itemCount: state.categories.length,
                              itemBuilder: (context, index) {
                                final cat = state.categories[index];
                                return _buildCategoryItem(cat);
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryItem(Category category) {
    if (category.subCategories.isEmpty) {
      return ListTile(
        leading: _buildCategoryIcon(category),
        title: Text(category.name, style: const TextStyle(color: Colors.white)),
        onTap: () {
          setState(() => _selectedCategory = category);
          Navigator.pop(context);
        },
      );
    }

    return ExpansionTile(
      leading: _buildCategoryIcon(category),
      title: Text(
        category.name,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      childrenPadding: const EdgeInsets.only(left: 32),
      children: category.subCategories.map((sub) {
        return ListTile(
          leading: _buildCategoryIcon(sub, isSub: true),
          title: Text(sub.name, style: const TextStyle(color: Colors.white)),
          onTap: () {
            setState(() => _selectedCategory = sub);
            Navigator.pop(context);
          },
        );
      }).toList(),
    );
  }

  Widget _buildCategoryIcon(Category category, {bool isSub = false}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Color(
          int.parse(category.colorHex?.replaceAll('#', '0xFF') ?? '0xFF6366F1'),
        ).withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        _getIcon(category.iconCode),
        color: Color(
          int.parse(category.colorHex?.replaceAll('#', '0xFF') ?? '0xFF6366F1'),
        ),
        size: isSub ? 16 : 20,
      ),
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
