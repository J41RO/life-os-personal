import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../bloc/transaction/transaction_bloc.dart';
import '../../bloc/transaction/transaction_event.dart';
import '../../bloc/transaction/transaction_state.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../widgets/transaction_list_item.dart';
import '../../../domain/entities/transaction_entity.dart';
import 'create_transaction_screen.dart';
import 'transaction_details_screen.dart';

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
  String _selectedFilter = 'all'; // all, expense, income, transfer
  // ignore: prefer_final_fields
  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  void _loadTransactions() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      final userId = userState.user.id!;
      context.read<TransactionBloc>().add(
            GetMonthlyTransactionsEvent(
              userId: userId,
              year: _selectedMonth.year,
              month: _selectedMonth.month,
            ),
          );
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Transacciones'),
            Text(
              _formatMonthYear(),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Advanced filters dialog
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Filtros avanzados próximamente'),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: BlocBuilder<UserBloc, UserState>(
          builder: (context, userState) {
            final currency =
                userState is UserLoaded ? userState.user.currency : 'COP';

            return BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, transactionState) {
                if (transactionState.status == TransactionStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (transactionState.status == TransactionStatus.success) {
                  final allTransactions = transactionState.transactions;

                  // Apply filter
                  final filteredTransactions = _selectedFilter == 'all'
                      ? allTransactions
                      : allTransactions
                          .where((t) => t.type == _selectedFilter)
                          .toList();

                  if (filteredTransactions.isEmpty) {
                    return _buildEmptyState();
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
                      // Filter chips
                      _buildFilterChips(),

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
                              entry['transactions'] as List<TransactionEntity>,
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
        ),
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
          return TransactionListItem(
            transaction: transaction,
            currency: currency,
            onTap: () => _navigateToDetails(transaction),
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

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: userBloc),
            BlocProvider.value(value: transactionBloc),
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
