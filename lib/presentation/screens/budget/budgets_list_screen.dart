import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/budget/budget_event.dart';
import '../../bloc/budget/budget_state.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../widgets/budget_card.dart';
import 'create_budget_screen.dart';
import '../../bloc/category/category_bloc.dart';

/// Screen to display the list of budgets for a specific month
class BudgetsListScreen extends StatefulWidget {
  /// Constructor
  const BudgetsListScreen({super.key});

  @override
  State<BudgetsListScreen> createState() => _BudgetsListScreenState();
}

class _BudgetsListScreenState extends State<BudgetsListScreen> {
  int _currentYear = DateTime.now().year;
  int _currentMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _loadBudgets();
  }

  void _loadBudgets() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      context.read<BudgetBloc>().add(GetMonthlyBudgetsEvent(
            userId: userState.user.id!,
            year: _currentYear,
            month: _currentMonth,
          ));
    }
  }

  void _changeMonth(int increment) {
    setState(() {
      _currentMonth += increment;
      if (_currentMonth > 12) {
        _currentMonth = 1;
        _currentYear++;
      } else if (_currentMonth < 1) {
        _currentMonth = 12;
        _currentYear--;
      }
    });
    _loadBudgets();
  }

  String _getMonthName(int month) {
    const months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre'
    ];
    return months[month - 1];
  }

  void _copyFromPreviousMonth() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Copiar Presupuestos'),
          content: const Text(
              'Esto copiará los presupuestos del mes anterior a este mes. Si ya existe un presupuesto para una categoría, se omitirá.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.read<BudgetBloc>().add(CopyBudgetsEvent(
                      userId: userState.user.id!,
                      year: _currentYear,
                      month: _currentMonth,
                    ));
              },
              child: const Text('Copiar'),
            ),
          ],
        ),
      );
    }
  }

  void _navigateToCreateBudget() async {
    final userBloc = context.read<UserBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final categoryBloc = context.read<CategoryBloc>();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: userBloc),
            BlocProvider.value(value: budgetBloc),
            BlocProvider.value(value: categoryBloc),
          ],
          child: const CreateBudgetScreen(),
        ),
      ),
    );
    if (result == true) {
      _loadBudgets();
    }
  }

  void _confirmDelete(int budgetId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Presupuesto'),
        content: const Text('¿Estás seguro de eliminar este presupuesto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<BudgetBloc>().add(DeleteBudgetEvent(budgetId));
              Navigator.pop(context);
              // Wait a bit or listen to state for reload, usually simplistic here:
              // Ideally the BlocListener handles the Success and reloads,
              // but Delete action happens in the list screen context.
              // We'll trust BlocListener to catch BudgetActionSuccess and reload.
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocListener<BudgetBloc, BudgetState>(
      listener: (context, state) {
        if (state is BudgetActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
          _loadBudgets(); // Reload after delete
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Presupuestos'),
          actions: [
            IconButton(
              onPressed: _loadBudgets,
              icon: const Icon(Icons.refresh),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'copy') {
                  _copyFromPreviousMonth();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'copy',
                  child: Text('Copiar del mes anterior'),
                ),
              ],
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _navigateToCreateBudget,
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            // Month Selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: isDark ? Colors.grey[900] : Colors.grey[100],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    '${_getMonthName(_currentMonth)} $_currentYear',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),

            Expanded(
              child: BlocBuilder<BudgetBloc, BudgetState>(
                builder: (context, state) {
                  if (state is BudgetLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is BudgetError) {
                    return Center(child: Text('Error: ${state.message}'));
                  } else if (state is BudgetLoaded) {
                    if (state.budgets.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.account_balance_wallet_outlined,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No hay presupuestos para este mes',
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: [
                        // Summary Card
                        Card(
                          margin: const EdgeInsets.all(16),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          color: theme.primaryColor.withValues(alpha: 0.1),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildSummaryItem(context, 'Presupuestado',
                                    state.totalBudgeted, Colors.blue),
                                _buildSummaryItem(
                                    context,
                                    'Gastado',
                                    state.totalSpent,
                                    state.totalSpent > state.totalBudgeted
                                        ? Colors.red
                                        : Colors.orange),
                              ],
                            ),
                          ),
                        ),

                        Expanded(
                          child: ListView.builder(
                            itemCount: state.budgets.length,
                            itemBuilder: (context, index) {
                              final budget = state.budgets[index];
                              return Dismissible(
                                key: Key('budget_${budget.id}'),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  color: Colors.red,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete,
                                      color: Colors.white),
                                ),
                                confirmDismiss: (direction) async {
                                  _confirmDelete(budget.id!);
                                  return false; // Let the dialog handle it
                                },
                                child: BudgetCard(
                                  budget: budget,
                                  onTap: () async {
                                    final userBloc = context.read<UserBloc>();
                                    final budgetBloc =
                                        context.read<BudgetBloc>();
                                    final categoryBloc =
                                        context.read<CategoryBloc>();

                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MultiBlocProvider(
                                          providers: [
                                            BlocProvider.value(value: userBloc),
                                            BlocProvider.value(
                                                value: budgetBloc),
                                            BlocProvider.value(
                                                value: categoryBloc),
                                          ],
                                          child: CreateBudgetScreen(
                                              budgetToEdit: budget),
                                        ),
                                      ),
                                    );
                                    if (result == true) _loadBudgets();
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
      BuildContext context, String label, double amount, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.format(amount),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }
}
