import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../domain/entities/account_entity.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_event.dart';
import '../../bloc/account/account_state.dart';
import 'create_account_screen.dart';

/// Screen to display the details of a specific account
class AccountDetailsScreen extends StatelessWidget {
  /// The account to display
  final AccountEntity account;

  /// Constructor
  const AccountDetailsScreen({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    return BlocListener<AccountBloc, AccountState>(
      listener: (context, state) {
        if (state is AccountUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cuenta actualizada correctamente')),
          );
          Navigator.pop(context); // Volver al home
        } else if (state is AccountDeactivated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cuenta archivada correctamente')),
          );
          Navigator.pop(context);
        } else if (state is AccountDeleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cuenta eliminada correctamente')),
          );
          Navigator.pop(context); // Volver al home
          Navigator.pop(context); // Cerrar detalles
        } else if (state is AccountError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detalles de Cuenta'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Editar Cuenta',
              onPressed: () => _navigateToEdit(context),
            ),
            IconButton(
              icon: const Icon(Icons.archive),
              tooltip: 'Archivar Cuenta',
              onPressed: () => _confirmArchive(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Eliminar Cuenta',
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor:
                            (account.color != null && account.color!.isNotEmpty)
                                ? Color(int.parse(
                                    account.color!.replaceAll('#', '0xFF')))
                                : Theme.of(context).colorScheme.primary,
                        child: Icon(
                          _getIconData(account.icon),
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        account.name,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        account.type.toUpperCase(),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Balance Actual',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currencyFormat.format(account.balance),
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: account.balance >= 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        context,
                        'Balance Inicial',
                        currencyFormat.format(account.initialBalance),
                        Icons.history,
                      ),
                      const Divider(),
                      _buildDetailRow(
                        context,
                        'Moneda',
                        account.currency,
                        Icons.attach_money,
                      ),
                      const Divider(),
                      _buildDetailRow(
                        context,
                        'Estado',
                        account.isActive ? 'Activa' : 'Inactiva',
                        Icons.toggle_on,
                        valueColor:
                            account.isActive ? Colors.green : Colors.grey,
                      ),
                      const Divider(),
                      _buildDetailRow(
                        context,
                        'Fecha Creación',
                        DateFormat.yMMMd('es').format(account.createdAt),
                        Icons.calendar_today,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      BuildContext context, String label, String value, IconData icon,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String? iconName) {
    switch (iconName) {
      case 'account_balance':
        return Icons.account_balance;
      case 'credit_card':
        return Icons.credit_card;
      case 'wallet':
        return Icons.wallet; // Mapped from 'account_balance_wallet'
      case 'savings':
        return Icons.savings;
      case 'attach_money':
        return Icons.attach_money;
      default:
        return Icons.account_balance_wallet;
    }
  }

  void _navigateToEdit(BuildContext context) async {
    // Navigate to CreateAccountScreen with accountToEdit
    // We assume CreateAccountScreen has been updated to accept an account
    final accountBloc = context.read<AccountBloc>();

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: accountBloc,
          child: CreateAccountScreen(
            currency: account.currency,
            accountToEdit: account, // New param
            isEditMode: true, // New param
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Cuenta'),
        content: const Text(
            '¿Estás seguro de que deseas eliminar esta cuenta? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AccountBloc>().add(
                    DeleteAccountEvent(
                        accountId: account.id!, userId: account.userId),
                  );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _confirmArchive(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Archivar cuenta?'),
        content: const Text(
          'La cuenta se ocultará de la lista principal, pero el historial de transacciones SE MANTENDRÁ guardado.\n\nNo perderás ningún dato.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AccountBloc>().add(
                    DeactivateAccountEvent(account.id!),
                  );
            },
            child: const Text('Sí, Archivar'),
          ),
        ],
      ),
    );
  }
}
