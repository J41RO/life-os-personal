import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/presentation/bloc/debt/debt_cubit.dart';
import 'package:life_os_finance/presentation/bloc/debt/debt_state.dart';
import 'package:life_os_finance/injection_container.dart';

/// Pantalla principal para la gestión de deudas.
/// Permite visualizar pasivos actuales y registrar nuevos compromisos.
class DebtManagementScreen extends StatelessWidget {
  const DebtManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<DebtCubit>()..loadDebts(),
      child: const _DebtManagementView(),
    );
  }
}

class _DebtManagementView extends StatelessWidget {
  const _DebtManagementView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Deudas'), centerTitle: true),
      body: BlocConsumer<DebtCubit, DebtState>(
        listener: (context, state) {
          if (state is DebtError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is DebtLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DebtLoaded) {
            if (state.debts.isEmpty) {
              return _EmptyDebtsView();
            }
            return _DebtsList(debts: state.debts);
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDebtDialog(context),
        label: const Text('Agregar Deuda'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDebtDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<DebtCubit>(),
        child: const _AddDebtForm(),
      ),
    );
  }
}

class _EmptyDebtsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.money_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No tienes deudas registradas',
            style: TextStyle(color: Colors.grey[600], fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text('¡Excelente trabajo manteniendo tus finanzas limpias!'),
        ],
      ),
    );
  }
}

class _DebtsList extends StatelessWidget {
  final List<Liability> debts;
  const _DebtsList({required this.debts});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: debts.length,
      itemBuilder: (context, index) {
        final debt = debts[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              debt.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${debt.type.displayName} | Tasa: ${debt.interestRate ?? 0}% | Vence: ${debt.dueDate != null ? DateFormat('dd/MM/yyyy').format(debt.dueDate!) : 'N/A'}',
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${debt.remainingAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Original: \$${debt.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
            onLongPress: () {
              context.read<DebtCubit>().removeDebt(debt.id);
            },
          ),
        );
      },
    );
  }
}

class _AddDebtForm extends StatefulWidget {
  const _AddDebtForm();

  @override
  State<_AddDebtForm> createState() => _AddDebtFormState();
}

class _AddDebtFormState extends State<_AddDebtForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _totalController = TextEditingController();
  final _remainingController = TextEditingController();
  final _interestController = TextEditingController();
  LiabilityType _selectedType = LiabilityType.other;
  DateTime? _dueDate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nueva Deuda',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre (ej: Tarjeta VIP)',
                ),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              DropdownButtonFormField<LiabilityType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: LiabilityType.values
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
              ),
              TextFormField(
                controller: _totalController,
                decoration: const InputDecoration(labelText: 'Monto Original'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              TextFormField(
                controller: _remainingController,
                decoration: const InputDecoration(labelText: 'Saldo Actual'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              TextFormField(
                controller: _interestController,
                decoration: const InputDecoration(
                  labelText: 'Tasa Interés Anual (%)',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Guardar Compromiso'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final debt = Liability(
        id: const Uuid().v4(),
        name: _nameController.text,
        type: _selectedType,
        currency: 'USD', // Por defecto para MVP
        totalAmount: double.parse(_totalController.text),
        remainingAmount: double.parse(_remainingController.text),
        interestRate: double.tryParse(_interestController.text),
        dueDate: _dueDate,
      );
      context.read<DebtCubit>().addDebt(debt);
      Navigator.pop(context);
    }
  }
}
