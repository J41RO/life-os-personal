import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../core/utils/currency_formatter.dart';

/// Widget for displaying a single transaction item in a list
class TransactionListItem extends StatelessWidget {
  /// The transaction entity
  final TransactionEntity transaction;

  /// The currency symbol to display
  final String currency;

  /// Tap callback
  final VoidCallback? onTap;

  /// Constructor
  const TransactionListItem({
    super.key,
    required this.transaction,
    this.currency = 'COP',
    this.onTap,
  });

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return 'Hoy';
    } else if (transactionDate == yesterday) {
      return 'Ayer';
    } else {
      return DateFormat('dd/MM').format(date);
    }
  }

  IconData _getIcon() {
    switch (transaction.type) {
      case 'expense':
        return Icons.trending_down;
      case 'income':
        return Icons.trending_up;
      case 'transfer':
        return Icons.sync_alt;
      default:
        return Icons.attach_money;
    }
  }

  Color _getColor() {
    switch (transaction.type) {
      case 'expense':
        return Colors.red;
      case 'income':
        return Colors.green;
      case 'transfer':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _formatAmount(double amount) {
    final formatted = CurrencyFormatter.format(amount, currency: currency);
    final prefix = transaction.type == 'expense' ? '-' : '+';
    return '$prefix$formatted $currency';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _getColor().withValues(alpha: 0.1),
          child: Icon(_getIcon(), color: _getColor()),
        ),
        title: Text(
          transaction.notes?.isNotEmpty == true
              ? transaction.notes!
              : _getDefaultTitle(),
          style: const TextStyle(fontWeight: FontWeight.w500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          _formatDate(transaction.transactionDate),
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Text(
          _formatAmount(transaction.amount),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _getColor(),
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  String _getDefaultTitle() {
    switch (transaction.type) {
      case 'expense':
        return 'Gasto';
      case 'income':
        return 'Ingreso';
      case 'transfer':
        return 'Transferencia';
      default:
        return 'Transacción';
    }
  }
}
