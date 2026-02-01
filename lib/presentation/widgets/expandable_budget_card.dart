import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/usecases/get_budget_progress_use_case.dart';
import '../../domain/usecases/get_budget_trend_data_use_case.dart';
import '../../domain/repositories/i_budget_repository.dart';
import '../../injection_container.dart';
import '../bloc/category/category_bloc.dart';
import '../core/utils/category_icon_mapper.dart';
import '../screens/budget/budget_transactions_sheet.dart';
import 'budget_trend_chart.dart';

class ExpandableBudgetCard extends StatefulWidget {
  final BudgetProgress progress;
  final VoidCallback onEdit;

  const ExpandableBudgetCard({
    super.key,
    required this.progress,
    required this.onEdit,
  });

  @override
  State<ExpandableBudgetCard> createState() => _ExpandableBudgetCardState();
}

class _ExpandableBudgetCardState extends State<ExpandableBudgetCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  final _currencyFormat = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 1.0) return Colors.redAccent;
    if (percentage >= 0.8) return Colors.orangeAccent;
    if (percentage >= 0.5) return Colors.blueAccent;
    return Colors.greenAccent;
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress;
    final color = _getProgressColor(progress.percentage);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: _isExpanded
              ? color.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          // Parte principal (siempre visible)
          InkWell(
            onTap: _toggleExpand,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(progress, color),
                  const SizedBox(height: 20),
                  _buildProgressBar(progress.percentage, color),
                  const SizedBox(height: 12),
                  _buildSummaryRow(progress, color),
                ],
              ),
            ),
          ),

          // Parte expandible
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: _buildExpandedContent(progress, color),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BudgetProgress progress, Color color) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, catState) {
        Category? category;
        if (catState is CategoryLoaded) {
          try {
            category = catState.categories.firstWhere(
              (c) => c.id == progress.budget.categoryId,
            );
          } catch (_) {}
        }

        return Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                (category != null && category.iconCode != null)
                    ? CategoryIconMapper.getIcon(category.iconCode)
                    : Icons.category_outlined,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category?.name ?? 'Categoría',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    _currencyFormat.format(progress.budget.amountLimit),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            // Porcentaje
            _buildPercentageBadge(progress.percentage, color),
            const SizedBox(width: 4),
            // Botón de editar
            IconButton(
              onPressed: widget.onEdit,
              icon: Icon(
                Icons.edit_outlined,
                size: 18,
                color: Colors.grey.withValues(alpha: 0.5),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              splashRadius: 18,
              tooltip: 'Editar presupuesto',
            ),
            const SizedBox(width: 4),
            // Flecha de expansión
            AnimatedRotation(
              turns: _isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                Icons.keyboard_arrow_down,
                color: Colors.grey.withValues(alpha: 0.5),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPercentageBadge(double percentage, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${(percentage * 100).toStringAsFixed(0)}%',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildProgressBar(double percentage, Color color) {
    final clampedPercentage = percentage.clamp(0.0, 1.0);

    return Stack(
      children: [
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        FractionallySizedBox(
          widthFactor: clampedPercentage,
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.7), color],
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(BudgetProgress progress, Color color) {
    final remaining = progress.budget.amountLimit - progress.actualExpense;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Consumido: ${_currencyFormat.format(progress.actualExpense)}',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        Row(
          children: [
            Text(
              'Restante: ${_currencyFormat.format(remaining.abs())}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: remaining >= 0 ? Colors.greenAccent : Colors.redAccent,
              ),
            ),
            const SizedBox(width: 8),
            // Indicador de días restantes
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${progress.daysRemaining}d',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpandedContent(BudgetProgress progress, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Column(
        children: [
          // Gráfico de tendencia
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildTrendChart(progress.budget),
          ),

          // Proyección
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildProjectionInsight(progress, color),
          ),

          // Historial
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildHistorySection(progress.budget),
          ),

          // Botones de acción
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                // Botón Ver Transacciones
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showBudgetTransactions(context, progress),
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('Ver Gastos'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white.withValues(alpha: 0.7),
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Botón Editar
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: color,
                      side: BorderSide(color: color.withValues(alpha: 0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showBudgetTransactions(BuildContext context, BudgetProgress progress) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BudgetTransactionsSheet(progress: progress),
    );
  }

  Widget _buildTrendChart(Budget budget) {
    return FutureBuilder<BudgetTrendData?>(
      future: _loadTrendData(budget),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data == null ||
            snapshot.data!.dailySpending.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.show_chart,
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'TENDENCIA DE GASTO',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BudgetTrendChart(
                data: snapshot.data!,
                height: 120,
                showLabels: true,
                compact: false,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProjectionInsight(BudgetProgress progress, Color color) {
    String message;
    IconData icon;
    Color iconColor;

    // Si no hay suficientes datos para proyectar, mostrar mensaje informativo
    if (!progress.hasReliableProjection) {
      final minDays = progress.budget.period == BudgetPeriod.weekly
          ? BudgetProgress.minDaysForWeeklyProjection
          : BudgetProgress.minDaysForMonthlyProjection;
      final daysNeeded = minDays - progress.daysElapsed;

      icon = Icons.hourglass_empty;
      iconColor = Colors.blueAccent;
      message = 'Recopilando datos. En $daysNeeded días tendrás proyecciones más precisas.';

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: iconColor.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROYECCIÓN',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    switch (progress.healthStatus) {
      case BudgetHealthStatus.excellent:
        icon = Icons.trending_down;
        iconColor = Colors.tealAccent;
        message = 'Excelente ritmo. Proyección: ${_currencyFormat.format(progress.projectedExpense)}';
        break;
      case BudgetHealthStatus.onTrack:
        icon = Icons.check_circle_outline;
        iconColor = Colors.blueAccent;
        message = 'Vas bien. Proyección: ${_currencyFormat.format(progress.projectedExpense)}';
        break;
      case BudgetHealthStatus.warning:
        icon = Icons.warning_amber_rounded;
        iconColor = Colors.orangeAccent;
        if (progress.projectedOverspend > 0) {
          message = 'A este ritmo gastarás ${_currencyFormat.format(progress.projectedExpense)}. '
              'Reduce ${_currencyFormat.format(progress.dailyReductionNeeded)}/día.';
        } else {
          message = 'Cuidado, estás cerca del límite.';
        }
        break;
      case BudgetHealthStatus.critical:
        icon = Icons.error_outline;
        iconColor = Colors.redAccent;
        message = 'Límite alcanzado. Quedan ${progress.daysRemaining} días.';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROYECCIÓN',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(Budget budget) {
    return FutureBuilder<List<BudgetPeriodHistory>>(
      future: _loadHistory(budget.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 50,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        final history = snapshot.data ?? [];
        if (history.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.history,
                  size: 20,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                const SizedBox(width: 12),
                Text(
                  'El historial se irá guardando mes a mes',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      Icons.history,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'HISTORIAL DE PERÍODOS',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              ...history.take(6).map((h) => _buildHistoryItem(h)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryItem(BudgetPeriodHistory history) {
    final isOverBudget = history.isOverBudget;
    final color = isOverBudget ? Colors.redAccent : Colors.greenAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          // Indicador de estado
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: history.isClosed ? color : Colors.blueAccent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          // Nombre del período
          Expanded(
            flex: 2,
            child: Text(
              history.periodName,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: history.isClosed ? 0.7 : 1),
                fontWeight: history.isClosed ? FontWeight.normal : FontWeight.bold,
              ),
            ),
          ),
          // Planificado
          Expanded(
            flex: 2,
            child: Text(
              _currencyFormat.format(history.plannedLimit),
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          // Real
          Expanded(
            flex: 2,
            child: Text(
              _currencyFormat.format(history.actualSpent),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          // Diferencia
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: Text(
              '${history.difference >= 0 ? '+' : ''}${_currencyFormat.format(history.difference)}',
              style: TextStyle(
                fontSize: 10,
                color: color.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Future<BudgetTrendData?> _loadTrendData(Budget budget) async {
    try {
      final useCase = sl<GetBudgetTrendDataUseCase>();
      final result = await useCase(budget);
      return result.fold((_) => null, (data) => data);
    } catch (e) {
      return null;
    }
  }

  Future<List<BudgetPeriodHistory>> _loadHistory(String budgetId) async {
    try {
      final repo = sl<IBudgetRepository>();
      final result = await repo.getPeriodHistory(budgetId, limit: 12);
      return result.fold((_) => [], (history) => history);
    } catch (e) {
      return [];
    }
  }
}
