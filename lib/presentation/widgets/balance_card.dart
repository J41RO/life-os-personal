import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Card widget to display total balance
class BalanceCard extends StatelessWidget {
  /// The balance amount
  final double balance;

  /// The currency code
  final String currency;

  /// Constructor
  const BalanceCard({
    super.key,
    required this.balance,
    required this.currency,
  });

  String _formatCurrency(double amount, String currency) {
    try {
      final formatter = NumberFormat.currency(
        symbol: '',
        decimalDigits: 0,
      );
      return '${formatter.format(amount)} $currency';
    } catch (e) {
      return '$amount $currency';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.primaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  'Balance Total',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _formatCurrency(balance, currency),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
