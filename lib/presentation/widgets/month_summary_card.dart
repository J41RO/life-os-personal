import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Card widget to display monthly income vs expenses
class MonthSummaryCard extends StatelessWidget {
  /// Title of the summary (e.g., Gastos)
  final String title;

  /// The amount value
  final double amount;

  /// The currency code
  final String currency;

  /// The icon to display
  final IconData icon;

  /// The color of the amount text and icon
  final Color color;

  /// Constructor
  const MonthSummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.currency,
    required this.icon,
    required this.color,
  });

  String _formatCurrency(double amount) {
    try {
      final formatter = NumberFormat.currency(
        symbol: '',
        decimalDigits: 0,
      );
      return formatter.format(amount);
    } catch (e) {
      return amount.toStringAsFixed(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _formatCurrency(amount),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              currency,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
