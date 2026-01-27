import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/sort_option.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../bloc/transaction/transaction_bloc.dart';
import '../../bloc/transaction/transaction_event.dart';
import '../../bloc/transaction/transaction_state.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_state.dart';
import '../../widgets/transaction_list_item.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/entities/account_entity.dart';
import 'create_transaction_screen.dart';
import 'transaction_details_screen.dart';
import '../../delegates/transaction_search_delegate.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_state.dart';
import '../../bloc/category/category_event.dart'; // Needed for GetUserCategories if check required
import '../../../domain/entities/category_entity.dart';

/// Screen that displays a complete list of transactions with filtering options.
class TransactionsListScreen extends StatelessWidget {
  /// Constructor
  const TransactionsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TransactionsListView();
  }
}

/// A stateful widget that displays the list of transactions.
class TransactionsListView extends StatefulWidget {
  /// Constructor
  const TransactionsListView({super.key});

  @override
  State<TransactionsListView> createState() => _TransactionsListViewState();
}

class _TransactionsListViewState extends State<TransactionsListView> {
  SortOption _currentSort = SortOption.dateDesc;
  String _selectedFilter = 'all'; // all, expense, income, transfer
  // ignore: prefer_final_fields
  DateTime _selectedMonth = DateTime.now();
  int? _selectedAccountId;
  String? _selectedAccountName;
  int? _selectedCategoryId;
  String? _selectedCategoryName;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  void _loadTransactions() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      final userId = userState.user.id!;

      if (_selectedCategoryId != null) {
        context
            .read<TransactionBloc>()
            .add(GetTransactionsByCategoryEvent(_selectedCategoryId!));
      } else if (_selectedAccountId != null) {
        context
            .read<TransactionBloc>()
            .add(GetTransactionsByAccountEvent(_selectedAccountId!));
      } else {
        context.read<TransactionBloc>().add(
              GetMonthlyTransactionsEvent(
                userId: userId,
                year: _selectedMonth.year,
                month: _selectedMonth.month,
                targetCurrency: userState.user.currency,
                sortOption: _currentSort,
              ),
            );
      }

      // Ensure categories are loaded for details screen lookup
      context.read<CategoryBloc>().add(GetUserCategoriesEvent(userId: userId));
    }
  }

  void _clearAccountFilter() {
    setState(() {
      _selectedAccountId = null;
      _selectedAccountName = null;
    });
    _loadTransactions();
  }

  void _clearCategoryFilter() {
    setState(() {
      _selectedCategoryId = null;
      _selectedCategoryName = null;
    });
    _loadTransactions();
  }

  void _showFilterDialog() {
    final accountBloc = context.read<AccountBloc>();
    final categoryBloc = context.read<CategoryBloc>(); // Capture CategoryBloc

    // Trigger load categories if needed
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      categoryBloc.add(GetUserCategoriesEvent(userId: userState.user.id!));
    }

    showDialog(
      context: context,
      builder: (context) {
        int? tempAccountId = _selectedAccountId;
        String? tempAccountName = _selectedAccountName;
        int? tempCategoryId = _selectedCategoryId;
        String? tempCategoryName = _selectedCategoryName;

        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: accountBloc),
            BlocProvider.value(value: categoryBloc),
          ],
          child: StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                title: const Text('Filtros'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Account Filter ---
                      const Text('Por Cuenta:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      BlocBuilder<AccountBloc, AccountState>(
                        builder: (context, state) {
                          List<AccountEntity> accounts = [];
                          if (state is AccountsLoaded) {
                            accounts = state.accounts;
                          }

                          return DropdownButton<int>(
                            isExpanded: true,
                            hint: const Text('Todas las cuentas'),
                            value: tempAccountId,
                            items: [
                              const DropdownMenuItem<int>(
                                value: null,
                                child: Text('Todas las cuentas'),
                              ),
                              ...accounts.map((account) {
                                return DropdownMenuItem<int>(
                                  value: account.id,
                                  child: Text(account.name),
                                );
                              }),
                            ],
                            onChanged: (value) {
                              setStateDialog(() {
                                tempAccountId = value;
                                if (value != null) {
                                  // Mutual Exclusion: Clear Category
                                  tempCategoryId = null;
                                  tempCategoryName = null;

                                  tempAccountName = accounts
                                      .firstWhere((a) => a.id == value)
                                      .name;
                                } else {
                                  tempAccountName = null;
                                }
                              });
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // --- Category Filter ---
                      const Text('Por Categoría:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      BlocBuilder<CategoryBloc, CategoryState>(
                        builder: (context, state) {
                          List<CategoryEntity> categories = [];
                          if (state is CategoriesLoaded) {
                            categories = state.categories;
                          }

                          return DropdownButton<int>(
                            isExpanded: true,
                            hint: const Text('Todas las categorías'),
                            value: tempCategoryId,
                            items: [
                              const DropdownMenuItem<int>(
                                value: null,
                                child: Text('Todas las categorías'),
                              ),
                              ...categories.map((category) {
                                return DropdownMenuItem<int>(
                                  value: category.id,
                                  child: Text(category.name),
                                );
                              }),
                            ],
                            onChanged: (value) {
                              setStateDialog(() {
                                tempCategoryId = value;
                                if (value != null) {
                                  // Mutual Exclusion: Clear Account
                                  tempAccountId = null;
                                  tempAccountName = null;

                                  tempCategoryName = categories
                                      .firstWhere((c) => c.id == value)
                                      .name;
                                } else {
                                  tempCategoryName = null;
                                }
                              });
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedAccountId = tempAccountId;
                        _selectedAccountName = tempAccountName;
                        _selectedCategoryId = tempCategoryId;
                        _selectedCategoryName = tempCategoryName;
                      });
                      _loadTransactions();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Aplicar'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
  }

  Future<void> _onRefresh() async {
    _loadTransactions();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  String _formatMonthYear() {
    return DateFormat('MMMM yyyy', 'es').format(_selectedMonth);
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
    _loadTransactions();
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
    _loadTransactions();
  }

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
      helpText: 'Selecciona un mes',
      cancelText: 'Cancelar',
      confirmText: 'Seleccionar',
      fieldLabelText: 'Fecha',
      fieldHintText: 'Mes/Año',
      builder: (context, child) {
        return child!;
      },
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
      });
      _loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment:
              MainAxisAlignment.center, // Center the date selector
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: _previousMonth,
            ),
            InkWell(
              onTap: _pickMonth, // Allow direct picking
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    const Text('Transacciones', style: TextStyle(fontSize: 12)),
                    Text(
                      _formatMonthYear(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _nextMonth,
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              final userBloc = context.read<UserBloc>();
              final transactionBloc = context.read<TransactionBloc>();
              showSearch(
                context: context,
                delegate: TransactionSearchDelegate(
                  transactionBloc: transactionBloc,
                  userBloc: userBloc,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filros activos (Cuenta)
          if (_selectedAccountId != null) ...[
            Container(
              color: Colors.blue.withValues(alpha: 0.1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.account_balance,
                      size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Cuenta: $_selectedAccountName',
                          style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold))),
                  IconButton(
                      icon:
                          const Icon(Icons.close, size: 16, color: Colors.blue),
                      onPressed: _clearAccountFilter)
                ],
              ),
            ),
          ],

          // Filtros activos (Categoría)
          if (_selectedCategoryId != null) ...[
            Container(
              color: Colors.orange.withValues(alpha: 0.1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.category, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Categoría: $_selectedCategoryName',
                          style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold))),
                  IconButton(
                      icon: const Icon(Icons.close,
                          size: 16, color: Colors.orange),
                      onPressed: _clearCategoryFilter)
                ],
              ),
            ),
          ],
          _buildSortHeader(),
          _buildFilterChips(),

          // Lista de contenido
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: BlocBuilder<UserBloc, UserState>(
                builder: (context, userState) {
                  String currency =
                      userState is UserLoaded ? userState.user.currency : 'COP';

                  // Override currency if filtering by account
                  if (_selectedAccountId != null) {
                    final accountState = context.read<AccountBloc>().state;
                    if (accountState is AccountsLoaded) {
                      try {
                        final account = accountState.accounts
                            .firstWhere((a) => a.id == _selectedAccountId);
                        currency = account.currency;
                      } catch (_) {}
                    }
                  }

                  // Listen to AccountBloc to update currencies
                  return BlocBuilder<AccountBloc, AccountState>(
                    builder: (context, accountState) {
                      return BlocBuilder<TransactionBloc, TransactionState>(
                        builder: (context, transactionState) {
                          if (transactionState.status ==
                              TransactionStatus.loading) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (transactionState.status ==
                              TransactionStatus.success) {
                            final allTransactions =
                                transactionState.transactions;

                            // Apply filter
                            final filteredTransactions =
                                _selectedFilter == 'all'
                                    ? allTransactions
                                    : allTransactions
                                        .where((t) => t.type == _selectedFilter)
                                        .toList();

                            if (filteredTransactions.isEmpty) {
                              // Scrollable empty state for RefreshIndicator
                              return LayoutBuilder(
                                builder: (context, constraints) {
                                  return SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    child: SizedBox(
                                      height: constraints.maxHeight,
                                      child: _buildEmptyState(),
                                    ),
                                  );
                                },
                              );
                            }

                            // Calculate totals
                            final totalIncome = filteredTransactions
                                .where((t) => t.type == 'income')
                                .fold(0.0, (sum, t) => sum + t.amount);

                            final totalExpenses = filteredTransactions
                                .where((t) => t.type == 'expense')
                                .fold(0.0, (sum, t) => sum + t.amount);

                            final net = totalIncome - totalExpenses;

                            // Group by date
                            final groupedTransactions =
                                _groupTransactionsByDate(filteredTransactions);

                            return Column(
                              children: [
                                // Summary card
                                _buildSummaryCard(
                                  totalIncome,
                                  totalExpenses,
                                  net,
                                  currency,
                                ),

                                // Transactions list
                                Expanded(
                                  child: ListView.builder(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: groupedTransactions.length,
                                    itemBuilder: (context, index) {
                                      final entry = groupedTransactions[index];
                                      return _buildDateGroup(
                                        entry['date'] as String,
                                        entry['transactions']
                                            as List<TransactionEntity>,
                                        entry['total'] as double,
                                        currency,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            );
                          }

                          return _buildEmptyState();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final userBloc =
              context.read<UserBloc>(); // Capture userBloc before navigation
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: userBloc,
                child: const CreateTransactionScreen(),
              ),
            ),
          );

          if (result == true && mounted) {
            _loadTransactions();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSortHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey.shade100,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _toggleSort(SortOption.dateDesc),
              child: Row(
                children: [
                  const Text('Fecha',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  if (_currentSort == SortOption.dateDesc)
                    const Icon(Icons.arrow_drop_down, size: 20),
                  if (_currentSort == SortOption.dateAsc)
                    const Icon(Icons.arrow_drop_up, size: 20),
                ],
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _toggleSort(SortOption.amountDesc),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('Monto',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  if (_currentSort == SortOption.amountDesc)
                    const Icon(Icons.arrow_drop_down, size: 20),
                  if (_currentSort == SortOption.amountAsc)
                    const Icon(Icons.arrow_drop_up, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleSort(SortOption target) {
    setState(() {
      if (target == SortOption.dateDesc) {
        if (_currentSort == SortOption.dateDesc) {
          _currentSort = SortOption.dateAsc;
        } else {
          _currentSort = SortOption.dateDesc;
        }
      } else if (target == SortOption.amountDesc) {
        if (_currentSort == SortOption.amountDesc) {
          _currentSort = SortOption.amountAsc;
        } else {
          _currentSort = SortOption.amountDesc;
        }
      }
    });
    _loadTransactions();
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('Todos', 'all', Icons.all_inclusive),
            const SizedBox(width: 8),
            _buildFilterChip('Gastos', 'expense', Icons.trending_down),
            const SizedBox(width: 8),
            _buildFilterChip('Ingresos', 'income', Icons.trending_up),
            const SizedBox(width: 8),
            _buildFilterChip('Transferencias', 'transfer', Icons.sync_alt),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, IconData icon) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => _onFilterChanged(value),
    );
  }

  Widget _buildSummaryCard(
    double income,
    double expenses,
    double net,
    String currency,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  'Ingresos',
                  income,
                  currency,
                  Colors.green,
                  Icons.trending_up,
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey.shade300,
                ),
                _buildSummaryItem(
                  'Gastos',
                  expenses,
                  currency,
                  Colors.red,
                  Icons.trending_down,
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  net >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                  color: net >= 0 ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Neto: ${_formatAmount(net, currency)} $currency',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: net >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    double amount,
    String currency,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_formatAmount(amount, currency)} $currency',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildDateGroup(
    String dateLabel,
    List<TransactionEntity> transactions,
    double total,
    String currency,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              Text(
                '${_formatAmount(total, currency)} $currency',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: total >= 0 ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ),
        ...transactions.map((transaction) {
          String txCurrency = currency;
          final accountState = context.read<AccountBloc>().state;
          if (accountState is AccountsLoaded) {
            try {
              final account = accountState.accounts
                  .firstWhere((a) => a.id == transaction.accountId);
              txCurrency = account.currency;
            } catch (_) {}
          }

          return TransactionListItem(
            transaction: transaction,
            currency: txCurrency,
            homeCurrency: currency,
            onTap: () => _navigateToDetails(transaction),
            onStatusToggle: (isPending) {
              context.read<TransactionBloc>().add(
                    UpdateTransactionEvent(
                      transaction.copyWith(isPending: isPending),
                      targetCurrency: currency,
                    ),
                  );
            },
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay transacciones',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea tu primera transacción',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _groupTransactionsByDate(
    List<TransactionEntity> transactions,
  ) {
    // If not sorting by date, return flat list in a single group
    if (_currentSort == SortOption.amountDesc ||
        _currentSort == SortOption.amountAsc) {
      final total = transactions.fold<double>(0.0, (sum, t) {
        if (t.type == 'income') {
          return sum + t.amount;
        } else if (t.type == 'expense') {
          return sum - t.amount;
        }
        return sum;
      });
      return [
        {
          'date': 'Resultados ordenados por monto',
          'transactions': transactions,
          'total': total,
        }
      ];
    }

    final Map<String, List<TransactionEntity>> grouped = {};

    for (final transaction in transactions) {
      final dateLabel = _getDateLabel(transaction.transactionDate);
      if (!grouped.containsKey(dateLabel)) {
        grouped[dateLabel] = [];
      }
      grouped[dateLabel]!.add(transaction);
    }

    // Convert to list and calculate totals
    final List<Map<String, dynamic>> result = [];
    grouped.forEach((date, transactionsList) {
      final total = transactionsList.fold<double>(0.0, (sum, t) {
        if (t.type == 'income') {
          return sum + t.amount;
        } else if (t.type == 'expense') {
          return sum - t.amount;
        }
        return sum;
      });

      result.add({
        'date': date,
        'transactions': transactionsList,
        'total': total,
      });
    });

    return result;
  }

  String _getDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return 'Hoy';
    } else if (transactionDate == yesterday) {
      return 'Ayer';
    } else {
      return DateFormat('EEEE, d MMMM', 'es').format(date);
    }
  }

  String _formatAmount(double amount, String currency) {
    return CurrencyFormatter.format(amount.abs(), currency: currency);
  }

  Future<void> _navigateToDetails(TransactionEntity transaction) async {
    final userBloc = context.read<UserBloc>();
    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final accountBloc = context.read<AccountBloc>();

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: userBloc),
            BlocProvider.value(value: transactionBloc),
            BlocProvider.value(value: categoryBloc),
            BlocProvider.value(value: accountBloc),
          ],
          child: TransactionDetailsScreen(transaction: transaction),
        ),
      ),
    );

    if ((result == true || result == null) && mounted) {
      // Reload if edited or deleted (we can assume reload on return for safety)
      _loadTransactions();
    }
  }
}
