import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../../domain/repositories/i_budget_repository.dart';
import '../../../domain/usecases/get_budget_progress_use_case.dart';
import '../../../injection_container.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/dashboard/dashboard_bloc.dart';
import '../../bloc/dashboard/dashboard_state.dart';
import '../../core/utils/category_icon_mapper.dart';
import '../transactions/transaction_detail_sheet.dart';

/// Bottom sheet que muestra las transacciones que componen el gasto de un presupuesto.
/// Permite al usuario ver el detalle de cada transacción que afecta su presupuesto.
class BudgetTransactionsSheet extends StatefulWidget {
  final BudgetProgress progress;

  const BudgetTransactionsSheet({
    super.key,
    required this.progress,
  });

  @override
  State<BudgetTransactionsSheet> createState() => _BudgetTransactionsSheetState();
}

class _BudgetTransactionsSheetState extends State<BudgetTransactionsSheet> {
  List<Transaction>? _transactions;
  bool _isLoading = true;
  String? _error;

  final _currencyFormat = NumberFormat.currency(
    locale: 'es_CO',
    symbol: r'$',
    decimalDigits: 0,
  );

  final _dateFormat = DateFormat('dd MMM', 'es_CO');

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final repository = sl<IBudgetRepository>();
      final budget = widget.progress.budget;

      // Calcular fechas del período actual
      final now = DateTime.now();
      DateTime startDate;
      DateTime endDate;

      if (budget.period == BudgetPeriod.weekly) {
        final daysToSubtract = now.weekday - 1;
        startDate = DateTime(now.year, now.month, now.day - daysToSubtract);
        endDate = startDate.add(const Duration(days: 6, hours: 23, minutes: 59));
      } else {
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0, 23, 59);
      }

      final result = await repository.getBudgetTransactions(
        budget,
        startDate,
        endDate,
      );

      if (mounted) {
        result.fold(
          (failure) => setState(() {
            _error = 'Error al cargar transacciones';
            _isLoading = false;
          }),
          (transactions) => setState(() {
            _transactions = transactions;
            _isLoading = false;
          }),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error inesperado';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          Flexible(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, catState) {
        Category? category;
        if (catState is CategoryLoaded) {
          try {
            category = catState.categories.firstWhere(
              (c) => c.id == widget.progress.budget.categoryId,
            );
          } catch (_) {}
        }

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Title row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      category != null
                          ? CategoryIconMapper.getIcon(category.iconCode)
                          : Icons.receipt_long_outlined,
                      color: Colors.redAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transacciones de ${category?.name ?? "Presupuesto"}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getPeriodLabel(),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Summary stats
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Total Gastado',
                      _currencyFormat.format(widget.progress.actualExpense),
                      Colors.redAccent,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    _buildStatItem(
                      'Transacciones',
                      _isLoading ? '...' : '${_transactions?.length ?? 0}',
                      Colors.blueAccent,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    _buildStatItem(
                      'Promedio',
                      _isLoading || _transactions == null || _transactions!.isEmpty
                          ? '-'
                          : _currencyFormat.format(
                              widget.progress.actualExpense / _transactions!.length,
                            ),
                      Colors.orangeAccent,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  String _getPeriodLabel() {
    final budget = widget.progress.budget;
    final now = DateTime.now();

    if (budget.period == BudgetPeriod.weekly) {
      final daysToSubtract = now.weekday - 1;
      final startDate = DateTime(now.year, now.month, now.day - daysToSubtract);
      final endDate = startDate.add(const Duration(days: 6));
      return '${_dateFormat.format(startDate)} - ${_dateFormat.format(endDate)}';
    } else {
      return DateFormat('MMMM yyyy', 'es_CO').format(now);
    }
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    if (_transactions == null || _transactions!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                color: Colors.white.withValues(alpha: 0.2),
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'No hay transacciones en este período',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Los gastos que registres en esta categoría aparecerán aquí',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _transactions!.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final transaction = _transactions![index];
        return _buildTransactionItem(transaction);
      },
    );
  }

  Widget _buildTransactionItem(Transaction transaction) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, catState) {
        Category? category;
        Category? parentCategory;

        if (catState is CategoryLoaded) {
          // Buscar la categoría de la transacción
          for (final cat in catState.categories) {
            if (cat.id == transaction.categoryId) {
              category = cat;
              break;
            }
            // Buscar en subcategorías
            for (final sub in cat.subCategories) {
              if (sub.id == transaction.categoryId) {
                category = sub;
                parentCategory = cat;
                break;
              }
            }
            if (category != null) break;
          }
        }

        return InkWell(
          onTap: () => _showTransactionDetail(transaction, category, parentCategory),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    CategoryIconMapper.getIcon(category?.iconCode),
                    color: _getCategoryColor(category),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category?.name ?? 'Sin categoría',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTransactionDate(transaction.date),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      if (transaction.note?.isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(
                          transaction.note!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),

                // Amount
                Text(
                  '-${_currencyFormat.format(transaction.amount)}',
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getCategoryColor(Category? category) {
    if (category?.colorHex != null) {
      try {
        return Color(int.parse(category!.colorHex!.replaceAll('#', '0xFF')));
      } catch (_) {}
    }
    return Colors.grey;
  }

  String _formatTransactionDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDay = DateTime(date.year, date.month, date.day);

    if (transactionDay == today) {
      return 'Hoy, ${DateFormat('HH:mm').format(date)}';
    } else if (transactionDay == yesterday) {
      return 'Ayer, ${DateFormat('HH:mm').format(date)}';
    } else {
      return DateFormat('dd MMM, HH:mm', 'es_CO').format(date);
    }
  }

  void _showTransactionDetail(
    Transaction transaction,
    Category? category,
    Category? parentCategory,
  ) {
    final dashboardState = context.read<DashboardBloc>().state;
    Account? account;

    if (dashboardState is DashboardLoaded) {
      try {
        account = dashboardState.summary.accounts.firstWhere(
          (a) => a.id == transaction.accountId,
        );
      } catch (_) {}
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailSheet(
        transaction: transaction,
        category: category,
        parentCategory: parentCategory,
        account: account,
      ),
    );
  }
}
