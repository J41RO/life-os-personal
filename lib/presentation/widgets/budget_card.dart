import 'package:flutter/material.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/icon_mapper.dart';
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
                    child: Builder(
                      builder: (context) {
                        final iconData =
                            IconMapper.getIconFromName(categoryIcon);
                        if (iconData != null) {
                          return Icon(
                            iconData,
                            color: categoryColor,
                            size: 24,
                          );
                        }
                        return Text(
                          categoryIcon,
                          style: const TextStyle(fontSize: 24),
                          textAlign: TextAlign.center,
                        );
                      },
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

                        // Deviation / Difference
                        Text(
                          'Diferencia: ${CurrencyFormatter.format(budget.remaining)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            // Positive remaining = Good (Green), Negative = Bad (Red)
                            color: budget.remaining >= 0
                                ? Colors.green
                                : Colors.red,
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
              // Enhanced Visual Chart (Bullet Chart)
              LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = constraints.maxWidth;
                  final spentRatio = percentage.clamp(0.0, 1.0);
                  final barWidth = maxWidth * spentRatio;

                  return Stack(
                    children: [
                      // Base Track (Total Budget) - Grey Bar
                      Container(
                        height: 12,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),

                      // Progress Bar (Spent) - Green/Orange/Red
                      Container(
                        height: 12,
                        width: barWidth,
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),

                      // Optional: Marker for Over Budget (if > 100%)
                      if (budget.usagePercentage > 1.0)
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 2,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
