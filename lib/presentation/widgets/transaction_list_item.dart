import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../core/utils/currency_formatter.dart';
import '../../../core/di/injection_container.dart';
import '../../domain/repositories/transaction_repository.dart';

/// Widget for displaying a single transaction item in a list
class TransactionListItem extends StatefulWidget {
  /// The transaction entity
  final TransactionEntity transaction;

  /// The currency symbol of the transaction
  final String currency;

  /// The user's main home currency
  final String homeCurrency;

  /// Tap callback
  final VoidCallback? onTap;

  /// Status toggle callback
  final Function(bool isPending)? onStatusToggle;

  /// Constructor
  const TransactionListItem({
    super.key,
    required this.transaction,
    this.currency = 'COP',
    this.homeCurrency = 'COP',
    this.onTap,
    this.onStatusToggle,
  });

  @override
  State<TransactionListItem> createState() => _TransactionListItemState();
}

class _TransactionListItemState extends State<TransactionListItem> {
  double? _equivalentAmount;

  @override
  void initState() {
    super.initState();
    _loadEquivalent();
  }

  @override
  void didUpdateWidget(covariant TransactionListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currency != widget.currency ||
        oldWidget.homeCurrency != widget.homeCurrency ||
        oldWidget.transaction.amount != widget.transaction.amount ||
        oldWidget.transaction.transactionDate !=
            widget.transaction.transactionDate) {
      _loadEquivalent();
    }
  }

  Future<void> _loadEquivalent() async {
    if (widget.currency == widget.homeCurrency) {
      if (mounted) setState(() => _equivalentAmount = null);
      return;
    }

    try {
      final repo = sl<TransactionRepository>();
      final result = await repo.getExchangeRateForDate(
        from: widget.currency,
        to: widget.homeCurrency,
        date: widget.transaction.transactionDate,
      );

      result.fold(
        (failure) => null,
        (rate) {
          if (mounted && rate != null) {
            setState(() {
              _equivalentAmount = widget.transaction.amount * rate;
            });
          }
        },
      );
    } catch (_) {
      // Silently fail for exchange rate lookup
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

  IconData _getIcon() {
    switch (widget.transaction.type) {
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
    switch (widget.transaction.type) {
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

  String _formatAmount(double amount, String curr) {
    final formatted = CurrencyFormatter.format(amount, currency: curr);
    final prefix = widget.transaction.type == 'expense' ? '-' : '+';
    return '$prefix$formatted $curr';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: widget.onTap,
        leading: CircleAvatar(
          backgroundColor: _getColor().withValues(alpha: 0.1),
          child: Icon(_getIcon(), color: _getColor()),
        ),
        title: Text(
          widget.transaction.notes?.isNotEmpty == true
              ? widget.transaction.notes!
              : _getDefaultTitle(),
          style: const TextStyle(fontWeight: FontWeight.w500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          _formatDate(widget.transaction.transactionDate),
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Amount Column
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatAmount(widget.transaction.amount, widget.currency),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getColor(),
                    fontSize: 16,
                  ),
                ),
                if (_equivalentAmount != null)
                  Text(
                    '≈ ${_formatAmount(_equivalentAmount!, widget.homeCurrency)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
            // Shield Toggle
            if (widget.onStatusToggle != null) ...[
              const SizedBox(width: 8),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  widget.transaction.isPending
                      ? Icons.verified_user_outlined
                      : Icons.verified_user,
                  color:
                      widget.transaction.isPending ? Colors.grey : Colors.green,
                  size: 20,
                ),
                tooltip:
                    widget.transaction.isPending ? 'Pendiente' : 'Confirmado',
                onPressed: () =>
                    widget.onStatusToggle!(!widget.transaction.isPending),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getDefaultTitle() {
    switch (widget.transaction.type) {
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
