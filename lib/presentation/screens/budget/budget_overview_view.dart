import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/budget/budget_event.dart';
import '../../bloc/budget/budget_state.dart';
import '../../bloc/dashboard/dashboard_bloc.dart';
import '../../bloc/dashboard/dashboard_event.dart';
import '../../bloc/dashboard/dashboard_state.dart';
import '../../../domain/usecases/get_budget_progress_use_case.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../widgets/expandable_budget_card.dart';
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
    final dashState = dashBloc.state;

    if (dashState is DashboardLoaded) {
      // Si el dashboard ya está cargado, cargar presupuestos directamente
      context.read<BudgetBloc>().add(LoadBudgets(dashState.user.id));
    } else if (dashState is DashboardInitial || dashState is DashboardLoading) {
      // Si el dashboard no está listo, cargar dashboard primero
      // El listener se encargará de cargar presupuestos cuando esté listo
      dashBloc.add(LoadDashboardData());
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
            return BlocConsumer<BudgetBloc, BudgetState>(
              listenWhen: (previous, current) =>
                  current is BudgetOperationSuccess,
              listener: (context, budgetState) {
                // Recargar presupuestos después de operación exitosa
                if (budgetState is BudgetOperationSuccess) {
                  context.read<BudgetBloc>().add(
                    LoadBudgets(dashState.user.id),
                  );
                }
              },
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
            return ExpandableBudgetCard(
              progress: progress,
              onEdit: () => _editBudget(context, progress.budget),
            );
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

  void _editBudget(BuildContext context, Budget budget) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateBudgetSheet(userId: budget.userId, budget: budget),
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
