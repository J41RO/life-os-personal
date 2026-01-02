import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction_entity.dart';

/// Widget for displaying a single transaction item in a list
class TransactionListItem extends StatelessWidget {
  /// The transaction entity
  final TransactionEntity transaction;

  /// Constructor
  const TransactionListItem({
    super.key,
    required this.transaction,
  });

  IconData _getTransactionIcon(String type) {
    switch (type.toLowerCase()) {
      case 'expense':
        return Icons.remove_circle_outline;
      case 'income':
        return Icons.add_circle_outline;
      case 'transfer':
        return Icons.swap_horiz;
      default:
        return Icons.circle_outlined;
    }
  }

  Color _getTransactionColor(String type) {
    switch (type.toLowerCase()) {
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

  @override
  Widget build(BuildContext context) {
    final color = _getTransactionColor(transaction.type);
    final isExpense = transaction.type.toLowerCase() == 'expense';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(
            _getTransactionIcon(transaction.type),
            color: color,
          ),
        ),
        title: Text(
          transaction.description ?? 'Transacción',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(_formatDate(transaction.transactionDate)),
        trailing: Text(
          '${isExpense ? '-' : '+'}\$${_formatCurrency(transaction.amount)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
