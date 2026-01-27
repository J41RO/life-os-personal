import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/debts/debts_bloc.dart';
import '../../bloc/debts/debts_event.dart';
import '../../bloc/debts/debts_state.dart';
import '../../../domain/entities/debt_entity.dart';

class AddDebtScreen extends StatefulWidget {
  final int userId;
  final DebtEntity? existingDebt;

  const AddDebtScreen({super.key, required this.userId, this.existingDebt});

  @override
  State<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends State<AddDebtScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _interestController = TextEditingController(); // Optional
  final _dateController = TextEditingController();

  String _type = 'borrow'; // 'borrow' (Deuda/Gasto) vs 'lend' (Préstamo/Activo)
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.existingDebt != null) {
      final d = widget.existingDebt!;
      _type = d.type;
      _contactController.text = d.contactName;
      _amountController.text = d.amount.toString(); // Assuming simple entry
      _descriptionController.text = d.description ?? '';
      _interestController.text = d.interestRate?.toString() ?? '';
      _selectedDate = d.dueDate;
      _dateController.text = DateFormat('yyyy-MM-dd').format(d.dueDate);
    } else {
      // Default 1 month due date
      _selectedDate = DateTime.now().add(const Duration(days: 30));
      _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    }
  }

  @override
  void dispose() {
    _contactController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _interestController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _saveDebt() {
    if (_formKey.currentState!.validate()) {
      final amount =
          double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0.0;
      final interest = _interestController.text.isNotEmpty
          ? double.tryParse(_interestController.text)
          : null;

      final updatedOrNewDebt = DebtEntity(
        id: widget.existingDebt?.id, // Keep ID if editing
        userId: widget.userId,
        type: _type,
        amount: amount,
        // If editing, preserve currentBalance logic?
        // If amount changed, how to handle balance? A simple way:
        // Update balance proportionally or reset it?
        // Usually if editing "Amount", it implies correcting total.
        // Let's assume balance = amount if new, or adjust if editing?
        // Simplicity: If editing, update currentBalance by the difference?
        // OR simpler: Reset balance to amount if it was full?
        // Let's just update amount. If User paid something, currentBalance < amount.
        // If user increases amount, currentBalance should increase by delta.
        currentBalance: widget.existingDebt != null
            ? widget.existingDebt!.currentBalance +
                (amount - widget.existingDebt!.amount)
            : amount,
        interestRate: interest,
        dueDate: _selectedDate!,
        contactName: _contactController.text.trim(),
        description: _descriptionController.text.trim(),
        isPaid: widget.existingDebt?.isPaid ?? false,
        createdAt: widget.existingDebt?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.existingDebt != null) {
        context.read<DebtsBloc>().add(UpdateDebtEvent(updatedOrNewDebt));
      } else {
        context.read<DebtsBloc>().add(CreateDebtEvent(updatedOrNewDebt));
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now()
          .subtract(const Duration(days: 365)), // Allow past dates?
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.existingDebt != null ? 'Editar Deuda' : 'Nueva Deuda')),
      body: BlocListener<DebtsBloc, DebtsState>(
        listener: (context, state) {
          if (state is DebtOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message), backgroundColor: Colors.green),
            );
            Navigator.pop(context, true); // Return success
          } else if (state is DebtsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Toggle Type
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'borrow',
                      label: Text('Debo Dinero'),
                      icon: Icon(Icons.money_off, color: Colors.red),
                    ),
                    ButtonSegment(
                      value: 'lend',
                      label: Text('Me Deben'),
                      icon: Icon(Icons.attach_money, color: Colors.green),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: widget.existingDebt != null
                      ? null // Disable type change if editing to prevent logic mess?
                      : (Set<String> newSelection) {
                          setState(() {
                            _type = newSelection.first;
                          });
                        },
                ),
                const SizedBox(height: 24),

                // Contact Name
                TextFormField(
                  controller: _contactController,
                  decoration: InputDecoration(
                    labelText: _type == 'borrow'
                        ? '¿A quién le debes?'
                        : '¿Quién te debe?',
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => v!.isEmpty ? 'Ingresa un nombre' : null,
                ),
                const SizedBox(height: 16),

                // Amount
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monto Total',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Ingresa un monto';
                    if (double.tryParse(v) == null) return 'Monto inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date
                TextFormField(
                  controller: _dateController,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Fecha Límite',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v!.isEmpty ? 'Selecciona una fecha' : null,
                ),
                const SizedBox(height: 16),

                // Interest (Optional)
                TextFormField(
                  controller: _interestController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tasa de Interés Anual (%)',
                    helperText: 'Opcional. Amortización simple.',
                    prefixIcon: Icon(Icons.percent),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // Description
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción / Notas',
                    prefixIcon: Icon(Icons.note),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveDebt,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                    child: Text(
                        widget.existingDebt != null
                            ? 'GUARDAR CAMBIOS'
                            : 'GUARDAR',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
