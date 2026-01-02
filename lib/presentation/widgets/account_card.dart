import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/account_entity.dart';

/// Card widget to display summary of an account
class AccountCard extends StatelessWidget {
  /// The account entity
  final AccountEntity account;

  /// Constructor
  const AccountCard({
    super.key,
    required this.account,
  });

  IconData _getAccountIcon(String type) {
    switch (type.toLowerCase()) {
      case 'bank':
        return Icons.account_balance;
      case 'cash':
        return Icons.attach_money;
      case 'credit':
        return Icons.credit_card;
      case 'savings':
        return Icons.savings;
      case 'investment':
        return Icons.trending_up;
      default:
        return Icons.account_balance_wallet;
    }
  }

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
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    _getAccountIcon(account.type),
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  if (!account.isActive)
                    const Icon(
                      Icons.block,
                      color: Colors.red,
                      size: 16,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                account.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                _formatCurrency(account.balance),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Text(
                account.currency,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
