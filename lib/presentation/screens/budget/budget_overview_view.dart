import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/budget/budget_event.dart';
import '../../bloc/budget/budget_state.dart';
import '../../bloc/dashboard/dashboard_bloc.dart';
import '../../bloc/dashboard/dashboard_event.dart';
import '../../bloc/dashboard/dashboard_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../../domain/usecases/get_budget_progress_use_case.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../core/utils/category_icon_mapper.dart';
import 'create_budget_sheet.dart';

class BudgetOverviewView extends StatefulWidget {
  const BudgetOverviewView({super.key});

  @override
  State<BudgetOverviewView> createState() => _BudgetOverviewViewState();
}

class _BudgetOverviewViewState extends State<BudgetOverviewView> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _refreshData();
      }
    });
  }

  void _refreshData() {
    final dashBloc = context.read<DashboardBloc>();
    if (dashBloc.state is DashboardInitial) {
      dashBloc.add(LoadDashboardData());
    } else if (dashBloc.state is DashboardLoaded) {
      context.read<BudgetBloc>().add(
        LoadBudgets((dashBloc.state as DashboardLoaded).user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DashboardBloc, DashboardState>(
      listenWhen: (previous, current) {
        if (previous is! DashboardLoaded && current is DashboardLoaded) {
          return true;
        }
        if (previous is DashboardLoaded && current is DashboardLoaded) {
          return previous.user.id != current.user.id;
        }
        return false;
      },
      listener: (context, dashState) {
        if (dashState is DashboardLoaded) {
          context.read<BudgetBloc>().add(LoadBudgets(dashState.user.id));
        }
      },
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, dashState) {
          final theme = Theme.of(context);

          if (dashState is DashboardLoaded) {
            return BlocBuilder<BudgetBloc, BudgetState>(
              buildWhen: (previous, current) => previous != current,
              builder: (context, budgetState) {
                return Scaffold(
                  backgroundColor: theme.scaffoldBackgroundColor,
                  body: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      _buildSliverAppBar(context),
                      _buildSliverContent(dashState, budgetState),
                    ],
                  ),
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: () =>
                        _showCreateBudgetSheet(context, dashState.user.id),
                    icon: const Icon(Icons.add),
                    label: const Text('Nuevo Presupuesto'),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  ),
                );
              },
            );
          }

          if (dashState is DashboardError) {
            return Scaffold(
              backgroundColor: theme.scaffoldBackgroundColor,
              body: Center(child: Text(dashState.message)),
            );
          }

          // Initial or Loading
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: const Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        title: Text(
          'Presupuestos',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: false,
      ),
    );
  }

  Widget _buildSliverContent(DashboardLoaded dashState, BudgetState state) {
    if (state is BudgetInitial ||
        state is BudgetLoading ||
        state is BudgetOperationSuccess) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state is BudgetsLoaded) {
      if (state.progressList.isEmpty) {
        return SliverFillRemaining(child: _buildEmptyState());
      }

      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index == 0) return _buildIntelligentSummary(state.progressList);
            if (index == 1) return const SizedBox(height: 24);
            final progress = state.progressList[index - 2];
            return _buildBudgetCard(progress);
          }, childCount: state.progressList.length + 2),
        ),
      );
    }

    if (state is BudgetError) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Text(
                state.message,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    return const SliverFillRemaining(
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildIntelligentSummary(List<BudgetProgress> progressList) {
    final totalLimit = progressList.fold(
      0.0,
      (sum, p) => sum + p.budget.amountLimit,
    );
    final totalActual = progressList.fold(
      0.0,
      (sum, p) => sum + p.actualExpense,
    );
    final totalPercentage = totalLimit > 0 ? totalActual / totalLimit : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RESUMEN INTELIGENTE',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'MI PLANIFICACIÓN',
                _currencyFormat.format(totalLimit),
                Icons.assignment_outlined,
                Colors.blueAccent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryCard(
                'MI REALIDAD',
                _currencyFormat.format(totalActual),
                Icons.visibility_outlined,
                _getProgressColor(totalPercentage),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BudgetProgress progress) {
    final color = _getProgressColor(progress.percentage);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: InkWell(
        onTap: () => _editBudget(context, progress.budget),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<CategoryBloc, CategoryState>(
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
                              ? CategoryIconMapper.getIcon(
                                  category.iconCode,
                                )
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
                              _currencyFormat.format(
                                progress.budget.amountLimit,
                              ),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildPercentageBadge(progress.percentage),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              _buildProgressBar(progress.percentage),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Consumido: ${_currencyFormat.format(progress.actualExpense)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    'Restante: ${_currencyFormat.format(progress.budget.amountLimit - progress.actualExpense)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: progress.percentage >= 1.0
                          ? Colors.red
                          : Colors.green,
                    ),
                  ),
                ],
              ),
              // Proyección Inteligente
              if (progress.daysElapsed > 0) ...[
                const SizedBox(height: 16),
                _buildProjectionInsight(progress),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectionInsight(BudgetProgress progress) {
    final theme = Theme.of(context);

    // Determinar el mensaje y el ícono según el estado
    String message;
    IconData icon;
    Color iconColor;

    switch (progress.healthStatus) {
      case BudgetHealthStatus.excellent:
        icon = Icons.trending_down;
        iconColor = Colors.tealAccent;
        message =
            'Excelente ritmo. Proyección: ${_currencyFormat.format(progress.projectedExpense)}';
        break;
      case BudgetHealthStatus.onTrack:
        icon = Icons.check_circle_outline;
        iconColor = Colors.blueAccent;
        message =
            'Vas bien. Proyección: ${_currencyFormat.format(progress.projectedExpense)}';
        break;
      case BudgetHealthStatus.warning:
        icon = Icons.warning_amber_rounded;
        iconColor = Colors.orangeAccent;
        if (progress.projectedOverspend > 0) {
          message =
              'A este ritmo gastarás ${_currencyFormat.format(progress.projectedExpense)}. '
              'Reduce ${_currencyFormat.format(progress.dailyReductionNeeded)}/día para cumplir.';
        } else {
          final diasText = progress.daysRemaining == 1 ? 'día' : 'días';
          message =
              'Cuidado, estás cerca del límite. Quedan ${progress.daysRemaining} $diasText.';
        }
        break;
      case BudgetHealthStatus.critical:
        icon = Icons.error_outline;
        iconColor = Colors.redAccent;
        final diasText = progress.daysRemaining == 1 ? 'día' : 'días';
        message =
            'Límite alcanzado. Quedan ${progress.daysRemaining} $diasText del período.';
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
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          // Mini indicador de días
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  '${progress.daysRemaining}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
                Text(
                  'días',
                  style: TextStyle(
                    fontSize: 8,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editBudget(BuildContext context, Budget budget) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateBudgetSheet(userId: budget.userId, budget: budget),
    );
  }

  Widget _buildProgressBar(double percentage) {
    final clampedPercentage = percentage.clamp(0.0, 1.0);
    final color = _getProgressColor(percentage);

    return Stack(
      children: [
        Container(
          height: 12,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        FractionallySizedBox(
          widthFactor: clampedPercentage,
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.7), color],
              ),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPercentageBadge(double percentage) {
    final color = _getProgressColor(percentage);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${(percentage * 100).toInt()}%',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 1.0) return Colors.redAccent;
    if (percentage >= 0.8) return Colors.orangeAccent;
    return Colors.tealAccent;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.pie_chart_outline,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 24),
          const Text(
            'No tienes presupuestos activos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '¡Define límites para tus categorías y toma el control!',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showCreateBudgetSheet(BuildContext context, String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateBudgetSheet(userId: userId),
    );
  }
}
