import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../domain/entities/recurring_transaction_entity.dart';
import '../../bloc/recurring/recurring_bloc.dart';
import '../../bloc/recurring/recurring_event.dart';
import '../../bloc/recurring/recurring_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/payee/payee_bloc.dart';
import 'add_recurring_screen.dart';

import 'recurring_calendar_screen.dart';
import 'balance_projection_screen.dart';

class RecurringListScreen extends StatefulWidget {
  final int userId;

  const RecurringListScreen({super.key, required this.userId});

  @override
  State<RecurringListScreen> createState() => _RecurringListScreenState();
}

class _RecurringListScreenState extends State<RecurringListScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<RecurringBloc>()
        .add(LoadRecurringTransactionsEvent(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacciones Recurrentes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Calendario',
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                            value: context.read<RecurringBloc>(),
                            child:
                                RecurringCalendarScreen(userId: widget.userId),
                          )));
            },
          ),
          IconButton(
            icon: const Icon(Icons.show_chart),
            tooltip: 'Proyección',
            onPressed: () {
              // We need AccountBloc for balance and RecurringBloc for txs
              final accountBloc = context.read<AccountBloc>();
              final recurringBloc = context.read<RecurringBloc>();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MultiBlocProvider(
                            providers: [
                              BlocProvider.value(value: accountBloc),
                              BlocProvider.value(value: recurringBloc),
                            ],
                            child:
                                BalanceProjectionScreen(userId: widget.userId),
                          )));
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAddScreen(context),
          ),
        ],
      ),
      body: BlocConsumer<RecurringBloc, RecurringState>(
        listener: (context, state) {
          if (state.status == RecurringStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.errorMessage ?? 'Error desconocido'),
                  backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state.status == RecurringStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.recurringTransactions.isEmpty) {
            return const Center(
              child: Text(
                'No tienes transacciones recurrentes.\n¡Crea una nueva!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: state.recurringTransactions.length,
            itemBuilder: (context, index) {
              final recurring = state.recurringTransactions[index];
              return _buildRecurringItem(recurring);
            },
          );
        },
      ),
    );
  }

  Widget _buildRecurringItem(RecurringTransactionEntity recurring) {
    final nextDate = DateFormat.yMMMd().format(recurring.nextRunDate);
    final frequencyLabel = _getFrequencyLabel(recurring.frequency);
    final isExpense = recurring.type == 'expense';
    final color = isExpense ? Colors.red : Colors.green;

    return Dismissible(
      key: Key(recurring.id.toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('¿Eliminar recurrencia?'),
            content: const Text(
                'Esta acción no eliminará las transacciones ya creadas, solo la regla futura.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancelar')),
              TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Eliminar')),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        if (recurring.id != null) {
          context
              .read<RecurringBloc>()
              .add(DeleteRecurringEvent(recurring.id!, widget.userId));
        }
      },
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(
              recurring.category?.icon != null
                  ? IconData(int.tryParse(recurring.category!.icon!) ?? 0xe532,
                      fontFamily: 'MaterialIcons')
                  : (isExpense ? Icons.arrow_upward : Icons.arrow_downward),
              color: color,
            ),
          ),
          title: Text(recurring.description ??
              recurring.category?.name ??
              'Sin descripción'),
          subtitle: Text('$frequencyLabel • Próximo: $nextDate'),
          trailing: Text(
            CurrencyFormatter.format(recurring.amount,
                currency: 'COP'), // TODO: Dynamic User Currency
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          onTap: () {
            // Edit logic could go here
            _navigateToAddScreen(context, recurring: recurring);
          },
        ),
      ),
    );
  }

  String _getFrequencyLabel(Frequency frequency) {
    switch (frequency) {
      case Frequency.daily:
        return 'Diario';
      case Frequency.weekly:
        return 'Semanal';
      case Frequency.biweekly:
        return 'Quincenal';
      case Frequency.monthly:
        return 'Mensual';
      case Frequency.quarterly:
        return 'Trimestral';
      case Frequency.yearly:
        return 'Anual';
    }
  }

  void _navigateToAddScreen(BuildContext context,
      {RecurringTransactionEntity? recurring}) {
    // Prepare Blocs for the new screen
    final recurringBloc = context.read<RecurringBloc>();
    final accountBloc = context.read<AccountBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final payeeBloc = context.read<PayeeBloc>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: recurringBloc),
            BlocProvider.value(value: accountBloc),
            BlocProvider.value(value: categoryBloc),
            BlocProvider.value(value: payeeBloc),
          ],
          child: AddRecurringScreen(
              userId: widget.userId, existingTransaction: recurring),
        ),
      ),
    );
  }
}
