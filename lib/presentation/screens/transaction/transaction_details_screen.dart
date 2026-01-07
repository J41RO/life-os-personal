import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../bloc/transaction/transaction_bloc.dart';
import '../../bloc/transaction/transaction_event.dart';
import '../../bloc/user/user_bloc.dart';
import 'create_transaction_screen.dart';

/// Screen to view transaction details and perform actions (edit/delete)
class TransactionDetailsScreen extends StatelessWidget {
  /// The transaction to display
  final TransactionEntity transaction;

  /// Constructor
  const TransactionDetailsScreen({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    // We assume TransactionBloc is available in the context from the parent
    // If not, we might need to pass it or provide it.
    // Usually lists are inside a BlocProvider.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles de Transacción'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _navigateToEdit(context),
            tooltip: 'Editar',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context),
            tooltip: 'Eliminar',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAmountCard(context),
            const SizedBox(height: 24),
            _buildDetailRow(
              context,
              icon: Icons.calendar_today,
              label: 'Fecha',
              value:
                  DateFormat('dd/MM/yyyy').format(transaction.transactionDate),
            ),
            const Divider(),
            _buildDetailRow(
              context,
              icon: _getCategoryIcon(),
              label: 'Categoría',
              value: _getCategoryName(),
            ),
            const Divider(),
            _buildDetailRow(
              context,
              icon: Icons.account_balance_wallet,
              label: 'Cuenta',
              value:
                  'ID: ${transaction.accountId}', // TODO: Resolve Account Name if possible or pass Account Check later
              // Ideally we should have the Account Name here.
              // But TransactionEntity only has IDs.
              // For MVP we might just show "Cuenta" or we need to look it up from Bloc.
            ),
            if (transaction.type == 'transfer') ...[
              const Divider(),
              _buildDetailRow(
                context,
                icon: Icons.arrow_forward,
                label: 'Para Cuenta',
                value: 'ID: ${transaction.toAccountId}',
              ),
            ],
            const Divider(),
            _buildDetailRow(
              context,
              icon: Icons.notes,
              label: 'Nota',
              value: transaction.notes ?? 'Sin notas',
            ),
            const Divider(),
            _buildDetailRow(
              context,
              icon: Icons.tag,
              label: 'Tags',
              value: transaction.tags ?? 'Sin tags',
            ),
            const Divider(),
            _buildDetailRow(
              context,
              icon: Icons.repeat,
              label: 'Recurrente',
              value: transaction.isRecurring ? 'Sí' : 'No',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountCard(BuildContext context) {
    final color = _getColor();
    final prefix = transaction.type == 'expense' ? '-' : '+';
    // Access currency from user bloc if possible, or default.
    // Simplified for now.

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            _getTransactionIcon(),
            size: 48,
            color: color,
          ),
          const SizedBox(height: 16),
          Text(
            _getTransactionTypeLabel(),
            style: TextStyle(
              fontSize: 16,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$prefix${CurrencyFormatter.format(transaction.amount)}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTransactionIcon() {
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

  String _getTransactionTypeLabel() {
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

  IconData _getCategoryIcon() {
    // If we had category entity populated we could use it.
    // For now use generic.
    return Icons.category;
  }

  String _getCategoryName() {
    // Ideally resolve category name.
    // TransactionEntity only has categoryId.
    // We would need to look it up map from CategoryBloc or pass it in.
    // For MVP: Show ID or "Categoría"
    return transaction.categoryId != null
        ? 'Categoría ID: ${transaction.categoryId}'
        : 'N/A';
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Transacción'),
        content: const Text(
            '¿Estás seguro que deseas eliminar esta transacción? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Close dialog
              _deleteTransaction(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _deleteTransaction(BuildContext context) {
    context.read<TransactionBloc>().add(
          DeleteTransactionEvent(
            transactionId: transaction.id!,
            userId: transaction.userId,
            year: transaction.transactionDate.year,
            month: transaction.transactionDate.month,
          ),
        );
    // Pop back to list
    Navigator.of(context).pop();
  }

  Future<void> _navigateToEdit(BuildContext context) async {
    // Navigate to CreateTransactionScreen in edit mode
    final userBloc = context.read<UserBloc>();

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: userBloc,
          child: CreateTransactionScreen(transactionToEdit: transaction),
        ),
      ),
    );

    if (result == true && context.mounted) {
      Navigator.of(context).pop(true); // Pop details to refresh list
    }
  }
}
