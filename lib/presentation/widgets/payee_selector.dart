import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/payee/payee_bloc.dart';
import '../../domain/entities/payee_entity.dart';
import '../bloc/user/user_bloc.dart';
import '../bloc/user/user_state.dart';

class PayeeSelector extends StatefulWidget {
  final int? selectedPayeeId;
  final ValueChanged<int?> onChanged;

  const PayeeSelector({
    super.key,
    this.selectedPayeeId,
    required this.onChanged,
  });

  @override
  State<PayeeSelector> createState() => _PayeeSelectorState();
}

class _PayeeSelectorState extends State<PayeeSelector> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newPayeeController = TextEditingController();
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _loadPayees();
  }

  void _loadPayees() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded && userState.user.id != null) {
      context.read<PayeeBloc>().add(LoadPayees(userState.user.id!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PayeeBloc, PayeeState>(
      listener: (context, state) {
        if (state.status == PayeeStatus.success && _isCreating) {
          // If we were creating, select the new one (last one)
          if (state.payees.isNotEmpty) {
            // Check if name matches what we just created to be safe,
            // or just pick the last one assuming append.
            final newPayee = state.payees.last;
            if (newPayee.name == _newPayeeController.text) {
              widget.onChanged(newPayee.id);
              _isCreating = false;
              _newPayeeController.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Beneficiario creado')),
              );
            }
          }
        }
      },
      builder: (context, state) {
        final payees = state.payees;

        final selectedPayee = widget.selectedPayeeId != null
            ? payees.where((p) => p.id == widget.selectedPayeeId).firstOrNull
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '👤 Beneficiario / Pagador',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: widget.selectedPayeeId,
                    decoration: const InputDecoration(
                      labelText: 'Selecciona o escribe uno nuevo',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('Ninguno'),
                      ),
                      ...payees.map((payee) {
                        return DropdownMenuItem<int>(
                          value: payee.id,
                          child: Text(payee.name),
                        );
                      }),
                    ],
                    onChanged: widget.onChanged,
                    validator: (value) => null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _showAddPayeeDialog(context),
                    tooltip: 'Crear nuevo',
                  ),
                ),
                if (selectedPayee != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: IconButton(
                      icon: const Icon(Icons.edit),
                      tooltip: 'Editar/Eliminar',
                      onPressed: () =>
                          _showEditPayeeDialog(context, selectedPayee),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showAddPayeeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nuevo Beneficiario'),
          content: TextField(
            controller: _newPayeeController,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              hintText: 'Ej. Walmart, Juan Pérez',
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = _newPayeeController.text.trim();
                if (name.isNotEmpty) {
                  // Use the PARENT context to access the Blocs
                  final userState = context.read<UserBloc>().state;
                  if (userState is UserLoaded && userState.user.id != null) {
                    _isCreating = true;
                    // Create Entity
                    final newPayee = PayeeEntity(
                      userId: userState.user.id!,
                      name: name,
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                    );
                    context.read<PayeeBloc>().add(CreatePayee(newPayee));
                    Navigator.of(dialogContext).pop();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Error: Usuario no cargado')),
                    );
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _showEditPayeeDialog(BuildContext context, PayeeEntity payee) {
    _newPayeeController.text = payee.name;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Editar Beneficiario'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _newPayeeController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                // Confirm delete
                showDialog(
                  context: dialogContext,
                  builder: (confirmContext) => AlertDialog(
                    title: const Text('¿Eliminar?'),
                    content: const Text(
                        'Se eliminará este beneficiario de la lista, pero las transacciones antiguas lo conservarán (histórico) o quedarán sin asignar. ¿Continuar?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.of(confirmContext).pop(),
                          child: const Text('Cancelar')),
                      TextButton(
                        onPressed: () {
                          // Use PARENT context
                          context.read<PayeeBloc>().add(DeletePayee(payee.id!));
                          widget.onChanged(null); // Clear selection
                          Navigator.of(confirmContext).pop(); // Close confirm
                          Navigator.of(dialogContext).pop(); // Close edit
                        },
                        child: const Text('Eliminar',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Eliminar'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = _newPayeeController.text.trim();
                final userState = context.read<UserBloc>().state;
                if (name.isNotEmpty &&
                    name != payee.name &&
                    userState is UserLoaded) {
                  final updatedPayee =
                      payee.copyWith(name: name, updatedAt: DateTime.now());
                  context.read<PayeeBloc>().add(UpdatePayee(updatedPayee));
                }
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _newPayeeController.dispose();
    super.dispose();
  }
}
