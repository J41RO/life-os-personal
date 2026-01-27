import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/debts/debts_bloc.dart';
import '../../bloc/debts/debts_event.dart';
import '../../bloc/debts/debts_state.dart';
import '../../bloc/account/account_bloc.dart'; // Added
import '../../bloc/account/account_event.dart'; // Added
import '../../bloc/account/account_state.dart'; // Added
import '../../bloc/transaction/transaction_bloc.dart'; // Added
import '../../bloc/transaction/transaction_event.dart'; // Added
import '../../bloc/transaction/transaction_state.dart'; // Added
import '../../bloc/category/category_bloc.dart'; // Added
import '../../bloc/category/category_state.dart'; // Added
import '../../../domain/entities/debt_entity.dart';
import '../../../core/utils/currency_formatter.dart';
import 'add_debt_screen.dart';

class DebtDetailScreen extends StatefulWidget {
  final DebtEntity debt;

  const DebtDetailScreen({super.key, required this.debt});

  @override
  State<DebtDetailScreen> createState() => _DebtDetailScreenState();
}

class _DebtDetailScreenState extends State<DebtDetailScreen> {
  late DebtEntity _currentDebt;

  @override
  void initState() {
    super.initState();
    _currentDebt = widget.debt;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DebtsBloc, DebtsState>(
      listener: (context, state) {
        if (state is DebtsLoaded) {
          // Find the updated debt in the list to keep UI in sync
          try {
            final updated = (state.liabilities + state.assets)
                .firstWhere((d) => d.id == _currentDebt.id);
            setState(() {
              _currentDebt = updated;
            });
          } catch (_) {
            // Debt might have been deleted or not found
          }
        } else if (state is DebtOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(state.message), backgroundColor: Colors.green),
          );
          // If deleted, pop is handled by the action, but if updated, stay.
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_currentDebt.contactName),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _onEditDebt,
              tooltip: 'Editar',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: _onDeleteDebt,
              tooltip: 'Eliminar',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 24),
              _buildInfoSection(),
              const SizedBox(height: 32),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final isLend = _currentDebt.type == 'lend';
    final color = isLend ? Colors.green : Colors.red;
    final typeLabel = isLend ? 'Te deben' : 'Debes';

    final progress = _currentDebt.amount > 0
        ? (_currentDebt.amount - _currentDebt.currentBalance) /
            _currentDebt.amount
        : 1.0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              typeLabel.toUpperCase(),
              style: TextStyle(
                color: Colors.grey[400],
                letterSpacing: 1.2,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.format(_currentDebt.currentBalance,
                  currency: 'COP'),
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: _currentDebt.isPaid ? Colors.green : color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'de ${CurrencyFormatter.format(_currentDebt.amount, currency: 'COP')}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            LinearProgressIndicator(
              value: _currentDebt.isPaid ? 1.0 : progress,
              backgroundColor: Colors.grey[800],
              valueColor: AlwaysStoppedAnimation<Color>(
                  _currentDebt.isPaid ? Colors.green : color),
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _currentDebt.isPaid
                    ? '¡Pagado!'
                    : '${(progress * 100).toStringAsFixed(0)}% pagado',
                style: TextStyle(
                  color: _currentDebt.isPaid ? Colors.green : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Column(
      children: [
        _buildInfoTile(Icons.calendar_today, 'Fecha Límite',
            DateFormat('dd MMM yyyy').format(_currentDebt.dueDate)),
        if (_currentDebt.description != null &&
            _currentDebt.description!.isNotEmpty)
          _buildInfoTile(
              Icons.format_quote, 'Notas', _currentDebt.description!),
        if (_currentDebt.interestRate != null && _currentDebt.interestRate! > 0)
          _buildInfoTile(Icons.trending_up, 'Interés',
              '${_currentDebt.interestRate}% anual'),

        // Status days
        _buildStatusTile(),
      ],
    );
  }

  Widget _buildStatusTile() {
    final days = _currentDebt.daysRemaining;
    String text;
    Color color;
    IconData icon;

    if (_currentDebt.isPaid) {
      text = 'Completado';
      color = Colors.green;
      icon = Icons.check_circle;
    } else if (days < 0) {
      text = 'Vencido hace ${days.abs()} días';
      color = Colors.red;
      icon = Icons.warning;
    } else if (days == 0) {
      text = 'Vence hoy';
      color = Colors.orange;
      icon = Icons.access_time;
    } else {
      text = 'Vence en $days días';
      color = Colors.blue;
      icon = Icons.access_time;
    }

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: const Text('Estado', style: TextStyle(color: Colors.grey)),
      subtitle: Text(text,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey),
      title: Text(title, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16)),
    );
  }

  Widget _buildActionButtons() {
    if (_currentDebt.isPaid) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _showPaymentDialog,
        icon: const Icon(Icons.payments, color: Colors.black),
        label: const Text('REGISTRAR ABONO',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _showPaymentDialog() {
    final controller = TextEditingController();
    int? selectedAccountId;

    // Capture Blocs from the screen's context
    final accountBloc = context.read<AccountBloc>();
    final transactionBloc = context.read<TransactionBloc>();
    final debtsBloc = context.read<DebtsBloc>();

    // Trigger load accounts
    accountBloc.add(GetUserAccountsEvent(userId: _currentDebt.userId));

    showDialog(
      context: context,
      builder: (ctx) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: accountBloc),
          BlocProvider.value(value: transactionBloc),
          BlocProvider.value(value: debtsBloc),
        ],
        child: BlocListener<TransactionBloc, TransactionState>(
          listener: (context, state) {
            if (state.status == TransactionStatus.failure) {
              // Navigator.pop(ctx); // Close dialog if it's still open or just show error?
              // Ideally keep dialog open? But context 'ctx' is inside dialog.
              // Let's us show message on PARENT context if possible?
              // Using ctx for snackbar might fail if scaffold not in dialog.
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        'Error creando transacción: ${state.errorMessage}'),
                    backgroundColor: Colors.red),
              );
            } else if (state.status == TransactionStatus.success &&
                state.lastCreatedTransaction != null) {
              // Wait, DebtsDetail doesn't need to close on success of transaction,
              // but we closed the dialog manually in onPressed.
              // So this listener might be too late if dialog closed?
              // The dialog is closed in onPressed.
              // So this listener in the DIALOG will be disposed.
              // WE MUST LISTEN IN THE SCREEN, NOT THE DIALOG.
            }
          },
          child: AlertDialog(
            title: const Text('Registrar Abono'),
            content: StatefulBuilder(builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'Saldo pendiente: ${CurrencyFormatter.format(_currentDebt.currentBalance, currency: 'COP')}'),
                  const SizedBox(height: 16),

                  // Account Selector
                  const Text('Cuenta de Origen',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                  BlocBuilder<AccountBloc, AccountState>(
                    builder: (context, state) {
                      if (state is AccountLoading) {
                        return const LinearProgressIndicator();
                      }
                      if (state is AccountsLoaded) {
                        if (state.accounts.isEmpty) {
                          return const Text(
                              'No tienes cuentas activas. Crea una primero.',
                              style: TextStyle(color: Colors.red));
                        }

                        // Auto-select first if none selected
                        if (selectedAccountId == null &&
                            state.accounts.isNotEmpty) {
                          selectedAccountId = state.accounts.first.id;
                        }

                        return DropdownButton<int>(
                          isExpanded: true,
                          value: selectedAccountId,
                          items: state.accounts.map((acc) {
                            return DropdownMenuItem<int>(
                              value: acc.id,
                              child: Row(
                                children: [
                                  Icon(Icons.account_balance_wallet,
                                      color: Color(int.parse(
                                          (acc.color ?? '#000000')
                                              .replaceFirst('#', '0xFF'))),
                                      size: 16),
                                  const SizedBox(width: 8),
                                  Text(acc.name),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setDialogState(() {
                              selectedAccountId = val;
                            });
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Monto a abonar',
                      prefixText: '\$ ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              );
            }),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(controller.text);
                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Monto inválido')));
                    return;
                  }
                  if (selectedAccountId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Selecciona una cuenta')));
                    return;
                  }
                  if (amount > _currentDebt.currentBalance) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('El monto excede la deuda')));
                    return;
                  }

                  Navigator.pop(ctx);
                  _processPayment(amount, selectedAccountId!);
                },
                child: const Text('Abonar'),
              ),
            ],
          ),
        ), // Close BlocListener
      ),
    );
  }

  void _processPayment(double amount, int accountId) {
    // 1. Update Debt Logic
    final newBalance = _currentDebt.currentBalance - amount;
    // Tolerance for float comparison
    final isPaid = newBalance <= 0.01;

    final updatedDebt = _currentDebt.copyWith(
      currentBalance: isPaid ? 0.0 : newBalance,
      isPaid: isPaid,
    );
    context.read<DebtsBloc>().add(UpdateDebtEvent(updatedDebt));

    // 2. Resolve Category (Deudas/Préstamos)
    // We look for a category that matches the transaction type
    // If debt type is 'borrow' (Debo) -> Expense.
    // If debt type is 'lend' (Me Deben) -> Income.
    final isExpense = _currentDebt.type == 'borrow';
    final txType = isExpense ? 'expense' : 'income';

    int? resolvedCategoryId;
    final categoryState = context.read<CategoryBloc>().state;
    if (categoryState is CategoriesLoaded) {
      try {
        // Try to find "Deudas" or "Préstamos" or "Financial"
        final category = categoryState.categories.firstWhere((c) =>
            c.type == txType &&
            (c.name.toLowerCase().contains('deuda') ||
                c.name.toLowerCase().contains('préstamo') ||
                c.name.toLowerCase().contains('prestamo') ||
                c.name.toLowerCase().contains('financiero')));
        resolvedCategoryId = category.id;
      } catch (_) {
        // Not found, will be null
      }
    }

    // 3. Create Transaction Logic
    final now = DateTime.now();

    if (isExpense) {
      context.read<TransactionBloc>().add(CreateExpenseEvent(
            userId: _currentDebt.userId,
            accountId: accountId,
            amount: amount,
            transactionDate: now,
            categoryId: resolvedCategoryId,
            description: 'Pago deuda: ${_currentDebt.contactName}',
            isRecurring: false,
            targetCurrency: 'COP', // TODO: Get from user prefs
          ));
    } else {
      context.read<TransactionBloc>().add(CreateIncomeEvent(
            userId: _currentDebt.userId,
            accountId: accountId,
            amount: amount,
            transactionDate: now,
            categoryId: resolvedCategoryId,
            description: 'Abono de: ${_currentDebt.contactName}',
            isRecurring: false,
            targetCurrency: 'COP', // TODO: Get from user prefs
          ));
    }
  }

  void _onEditDebt() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<DebtsBloc>(),
          child: AddDebtScreen(
              userId: _currentDebt.userId, existingDebt: _currentDebt),
        ),
      ),
    );
    // DebtsBloc listener will handle update if Edit screen dispatches Update
  }

  void _onDeleteDebt() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar Deuda?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Close dialog
              if (_currentDebt.id != null) {
                context
                    .read<DebtsBloc>()
                    .add(DeleteDebtEvent(_currentDebt.id!));
              }
              Navigator.pop(context, true); // Close screen
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
