import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../bloc/exchange_rate/exchange_rate_bloc.dart';
import '../../bloc/exchange_rate/exchange_rate_event.dart';
import '../../bloc/exchange_rate/exchange_rate_state.dart';

class ExchangeRatesScreen extends StatelessWidget {
  const ExchangeRatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          sl<ExchangeRateBloc>()..add(GetExchangeRatesHistoryEvent()),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Tasas de Cambio'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    _showAddRateDialog(context);
                  },
                ),
              ],
            ),
            body: BlocBuilder<ExchangeRateBloc, ExchangeRateState>(
              builder: (context, state) {
                if (state is ExchangeRateLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is ExchangeRateLoaded) {
                  final history = state.history;
                  if (history.isEmpty) {
                    return const Center(
                      child: Text('No hay tasas registradas manualmente.'),
                    );
                  }
                  return ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];
                      // item is Map<String, dynamic> from DB
                      final from = item['from_currency'];
                      final to = item['to_currency'];
                      final rate = item['rate'];
                      final date = item['date']; // YYYY-MM-DD

                      return ListTile(
                        leading: CircleAvatar(child: Text(from)),
                        title: Text('$from  →  $to'),
                        subtitle: Text('Fecha: $date'),
                        trailing: Text(
                          rate.toStringAsFixed(2),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      );
                    },
                  );
                } else if (state is ExchangeRateError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
  }

  void _showAddRateDialog(BuildContext context) {
    // Requires a BuildContext that has ExchangeRateBloc, so we need to capture it or pass it.
    // However, the context passed to _showAddRateDialog is from the Scaffold, which is UNDER the BlocProvider
    // IF we call it from onPressed.

    // Wait, on actions onPressed, the context is the one from build, which *is* under BlocProvider?
    // No, BlocProvider creates the bloc for the child. The actions are in AppBar which is sibling to body?
    // Actually, BlocProvider wraps Scaffold. So context from build can access it if we use Builder or if specific context is used.

    // Actually, checking standard pattern:
    // Simply wrapping Scaffold with BlocProvider means `context.read<ExchangeRateBloc>()` works inside build method,
    // but we need to pass a context that has the bloc to the dialog.

    final bloc = context.read<ExchangeRateBloc>();

    showDialog(
      context: context,
      builder: (ctx) => _AddRateDialog(bloc: bloc),
    );
  }
}

class _AddRateDialog extends StatefulWidget {
  final ExchangeRateBloc bloc;
  const _AddRateDialog({required this.bloc});

  @override
  State<_AddRateDialog> createState() => _AddRateDialogState();
}

class _AddRateDialogState extends State<_AddRateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  String _fromCurrency = 'USD';
  String _toCurrency = 'COP';
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar Tasa Manual'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _fromCurrency,
                    items: ['USD', 'EUR', 'COP']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _fromCurrency = v!),
                    decoration: const InputDecoration(labelText: 'De'),
                  ),
                ),
                const Icon(Icons.arrow_forward),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _toCurrency,
                    items: ['COP', 'USD', 'EUR']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _toCurrency = v!),
                    decoration: const InputDecoration(labelText: 'A'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Tasa de Cambio',
                hintText: 'Ej: 4150.50',
                border: OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Requerido';
                if (double.tryParse(value) == null) return 'Inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Fecha: ${_selectedDate.toIso8601String().split('T')[0]}'),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                    }
                  },
                )
              ],
            )
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final rate = double.parse(_amountController.text);
              widget.bloc.add(SaveExchangeRateEvent(
                fromCurrency: _fromCurrency,
                toCurrency: _toCurrency,
                rate: rate,
                date: _selectedDate,
              ));

              Navigator.pop(context);

              // We could show a snackbar here or handle success state listener in main screen
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
