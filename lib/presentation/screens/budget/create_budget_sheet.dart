import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../../domain/usecases/get_budget_suggestion_use_case.dart';
import '../../../injection_container.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/budget/budget_event.dart';
import '../../bloc/budget/budget_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../core/utils/category_icon_mapper.dart';
import '../../widgets/premium_numeric_keypad.dart';

class CreateBudgetSheet extends StatefulWidget {
  final String userId;
  final Budget? budget;
  const CreateBudgetSheet({super.key, required this.userId, this.budget});

  @override
  State<CreateBudgetSheet> createState() => _CreateBudgetSheetState();
}

class _CreateBudgetSheetState extends State<CreateBudgetSheet> {
  String _amountString = '0';
  Category? _selectedCategory;
  BudgetPeriod _period = BudgetPeriod.monthly;
  BudgetSuggestion? _suggestion;
  bool _loadingSuggestion = false;

  final _copFormat = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    if (widget.budget != null) {
      _amountString = widget.budget!.amountLimit.toStringAsFixed(0);
      _period = widget.budget!.period;
    }
  }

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

  void _applySuggestion() {
    if (_suggestion != null) {
      setState(() {
        _amountString = _suggestion!.suggestedLimit.toStringAsFixed(0);
      });
    }
  }

  Future<void> _loadSuggestion(Category category) async {
    setState(() {
      _loadingSuggestion = true;
      _suggestion = null;
    });

    final useCase = sl<GetBudgetSuggestionUseCase>();
    final result = await useCase(
      categoryId: category.id,
      categoryName: category.name,
      period: _period,
    );

    if (mounted) {
      setState(() {
        _loadingSuggestion = false;
        result.fold(
          (_) => _suggestion = null,
          (suggestion) => _suggestion = suggestion,
        );
      });
    }
  }

  void _save() {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una categoría')),
      );
      return;
    }

    final amount = double.tryParse(_amountString) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El monto debe ser mayor a 0')),
      );
      return;
    }

    final budget = Budget(
      id: widget.budget?.id ?? const Uuid().v4(),
      userId: widget.userId,
      categoryId: _selectedCategory!.id,
      amountLimit: amount,
      period: _period,
    );

    context.read<BudgetBloc>().add(CreateBudget(budget));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.budget != null;

    return Container(
      padding: const EdgeInsets.only(top: 24, left: 24, right: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: BlocListener<BudgetBloc, BudgetState>(
        listener: (context, state) {
          if (state is BudgetOperationSuccess) {
            Navigator.pop(context);
          } else if (state is BudgetError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Editar Presupuesto' : 'Nuevo Presupuesto',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Amount Display
              Center(
                child: Text(
                  '\$ $_amountString',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Suggestion Card
              if (_suggestion != null || _loadingSuggestion)
                _buildSuggestionCard(),
              const SizedBox(height: 24),

              // Period Selector
              _buildPeriodSelector(),
              const SizedBox(height: 24),

              // Category Selector
              const Text(
                'Categoría',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
              _buildCategoryList(),
              const SizedBox(height: 24),

              // Numeric Keypad
              PremiumNumericKeypad(
                onDigitPressed: _onDigitPressed,
                onDeletePressed: _onDeletePressed,
                onClearPressed: () => setState(() => _amountString = '0'),
                onDonePressed: _save,
              ),

              if (isEditing) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    context.read<BudgetBloc>().add(
                      DeleteBudget(widget.budget!.id, widget.userId),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('ELIMINAR PRESUPUESTO'),
                ),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionCard() {
    if (_loadingSuggestion) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text(
              'Analizando historial...',
              style: TextStyle(color: Colors.blueAccent),
            ),
          ],
        ),
      );
    }

    if (_suggestion == null) return const SizedBox.shrink();

    final s = _suggestion!;
    final trendIcon = _getTrendIcon(s.trend);
    final trendColor = _getTrendColor(s.trend);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.greenAccent.withValues(alpha: 0.1),
            Colors.tealAccent.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: Colors.greenAccent,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Sugerencia Inteligente',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  s.confidenceDescription,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Estadísticas
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Promedio',
                  _copFormat.format(s.averageSpending),
                  Icons.analytics_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  'Rango',
                  '${_copFormat.format(s.minSpending)} - ${_copFormat.format(s.maxSpending)}',
                  Icons.swap_vert,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Tendencia',
                  _getTrendLabel(s.trend),
                  trendIcon,
                  color: trendColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  'Basado en',
                  '${s.transactionCount} trans. / ${s.monthsAnalyzed} meses',
                  Icons.history,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Botón de aplicar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _applySuggestion,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.check, size: 18),
              label: Text(
                'Usar ${_copFormat.format(s.suggestedLimit)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, {Color? color}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: color ?? Colors.white.withValues(alpha: 0.5),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 11,
                  color: color ?? Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getTrendIcon(SpendingTrend trend) {
    switch (trend) {
      case SpendingTrend.increasing:
        return Icons.trending_up;
      case SpendingTrend.decreasing:
        return Icons.trending_down;
      case SpendingTrend.stable:
        return Icons.trending_flat;
    }
  }

  Color _getTrendColor(SpendingTrend trend) {
    switch (trend) {
      case SpendingTrend.increasing:
        return Colors.orangeAccent;
      case SpendingTrend.decreasing:
        return Colors.greenAccent;
      case SpendingTrend.stable:
        return Colors.blueAccent;
    }
  }

  String _getTrendLabel(SpendingTrend trend) {
    switch (trend) {
      case SpendingTrend.increasing:
        return 'En aumento';
      case SpendingTrend.decreasing:
        return 'Disminuyendo';
      case SpendingTrend.stable:
        return 'Estable';
    }
  }

  Widget _buildPeriodSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildPeriodOption(BudgetPeriod.monthly, 'Mensual'),
          _buildPeriodOption(BudgetPeriod.weekly, 'Semanal'),
        ],
      ),
    );
  }

  Widget _buildPeriodOption(BudgetPeriod period, String label) {
    final isSelected = _period == period;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _period = period);
          // Recargar sugerencia con nuevo período
          if (_selectedCategory != null) {
            _loadSuggestion(_selectedCategory!);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimary
                  : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryList() {
    return BlocListener<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state is CategoryLoaded &&
            widget.budget != null &&
            _selectedCategory == null) {
          try {
            final expenseCategories = state.categories.where(
              (c) => c.type == CategoryType.expense,
            );
            final category = expenseCategories.firstWhere(
              (c) => c.id == widget.budget!.categoryId,
            );
            setState(() {
              _selectedCategory = category;
            });
            _loadSuggestion(category);
          } catch (_) {}
        }
      },
      child: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoaded) {
            final expenseCategories = state.categories
                .where((c) => c.type == CategoryType.expense)
                .toList();

            return SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: expenseCategories.length,
                itemBuilder: (context, index) {
                  final category = expenseCategories[index];
                  final isSelected = _selectedCategory?.id == category.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedCategory = category);
                      _loadSuggestion(category);
                    },
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: isSelected
                            ? Border.all(
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CategoryIconMapper.getIcon(category.iconCode),
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            category.name,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
