import 'package:flutter/material.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/entities/budget_entity.dart';

/// A card widget that displays budget details including progress and status.
class BudgetCard extends StatelessWidget {
  /// The budget entity to display.
  final BudgetEntity budget;

  /// Callback when the card is tapped (e.g., to edit).
  final VoidCallback? onTap;

  /// Creates a [BudgetCard].
  const BudgetCard({
    super.key,
    required this.budget,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Calculate colors based on status
    Color statusColor;
    if (budget.status == BudgetStatus.exceeded) {
      statusColor = Colors.red;
    } else if (budget.status == BudgetStatus.warning) {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.green;
    }

    final category = budget.category;
    // Fallback if category is missing (though it should ideally be there)
    final categoryName = category?.name ?? 'Sin Categoría';
    final categoryIcon = category?.icon ?? 'help_outline';
    final categoryColorHex = category?.color ?? 'FF9E9E9E';
    final categoryColor =
        Color(int.parse(categoryColorHex.replaceAll('#', ''), radix: 16));

    final percentage = budget.usagePercentage.clamp(0.0, 1.0);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getIconData(categoryIcon),
                      color: categoryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Restante: ${CurrencyFormatter.format(budget.remaining)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.format(budget.spent ?? 0),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      Text(
                        'de ${CurrencyFormatter.format(budget.amount + budget.rolloverAmount)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                      if (budget.rolloverAmount != 0)
                        Text(
                          '(${budget.rolloverAmount > 0 ? '+' : ''}${CurrencyFormatter.format(budget.rolloverAmount)} Remanente)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: budget.rolloverAmount > 0
                                ? Colors.green
                                : Colors.red,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    // Basic mapping, can be expanded or moved to a utility
    // Assuming iconName serves as a key or we can try to look it up in Icons
    // For now, returning a default or mapping common ones if needed.
    // Ideally this matches what's used in Category creation.
    // Since we don't have a string-to-icon map handy here without importing full Icon list,
    // we'll try to find it by name if possible or default.
    // NOTE: In a real app we'd have a shared IconMapper.
    switch (iconName) {
      case 'comida':
        return Icons.restaurant;
      case 'transporte':
        return Icons.directions_car;
      case 'casa':
        return Icons.home;
      case 'entretenimiento':
        return Icons.movie;
      case 'salud':
        return Icons.local_hospital;
      case 'educacion':
        return Icons.school;
      case 'banco':
        return Icons.account_balance;
      case 'regalo':
        return Icons.card_giftcard;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'fitness_center':
        return Icons.fitness_center;
      // Add more specific mappings as used in CreateCategoryScreen
      default:
        return Icons.category; // Fallback
    }
  }
}
