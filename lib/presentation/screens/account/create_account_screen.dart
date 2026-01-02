import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_event.dart';
import '../../bloc/account/account_state.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';

/// Screen for creating a new account
class CreateAccountScreen extends StatelessWidget {
  /// Constructor
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountBloc>(),
      child: const CreateAccountView(),
    );
  }
}

/// View content for Create Account
class CreateAccountView extends StatefulWidget {
  /// Constructor
  const CreateAccountView({super.key});

  @override
  State<CreateAccountView> createState() => _CreateAccountViewState();
}

class _CreateAccountViewState extends State<CreateAccountView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController(text: '0');

  String _selectedType = 'bank';
  String _selectedIcon = '🏦';
  String _selectedColor = '#2196F3'; // Blue default
  String _currency = 'COP';

  final Map<String, String> _accountTypes = {
    'bank': 'Banco',
    'cash': 'Efectivo',
    'credit': 'Tarjeta de Crédito',
    'savings': 'Ahorros',
    'investment': 'Inversión',
  };

  final Map<String, String> _accountIcons = {
    'bank': '🏦',
    'cash': '💵',
    'credit': '💳',
    'savings': '🐷',
    'investment': '📈',
  };

  final List<String> _colors = [
    '#2196F3', // Blue
    '#4CAF50', // Green
    '#F44336', // Red
    '#FF9800', // Orange
    '#9C27B0', // Purple
    '#00BCD4', // Cyan
    '#795548', // Brown
    '#607D8B', // Blue Grey
  ];

  @override
  void initState() {
    super.initState();
    _loadUserCurrency();
  }

  void _loadUserCurrency() {
    final userBloc = context.read<UserBloc>();
    if (userBloc.state is UserLoaded) {
      setState(() {
        _currency = (userBloc.state as UserLoaded).user.currency;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _createAccount() {
    if (_formKey.currentState!.validate()) {
      final userBloc = context.read<UserBloc>();
      if (userBloc.state is! UserLoaded) return;

      final userId = (userBloc.state as UserLoaded).user.id!;
      final balance = double.tryParse(
            _balanceController.text.replaceAll(',', ''),
          ) ??
          0;

      context.read<AccountBloc>().add(
            CreateAccountEvent(
              userId: userId,
              name: _nameController.text.trim(),
              type: _selectedType,
              initialBalance: balance,
              currency: _currency,
              icon: _selectedIcon,
              color: _selectedColor,
            ),
          );
    }
  }

  Color _hexToColor(String hexString) {
    var hex = hexString.replaceFirst('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    return Color(int.parse(hex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Cuenta'),
      ),
      body: BlocConsumer<AccountBloc, AccountState>(
        listener: (context, state) {
          if (state is AccountCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('¡Cuenta creada exitosamente!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop(true); // Return true to refresh
          } else if (state is AccountError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AccountLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Información de la Cuenta
                  Text(
                    '💼 Información de la Cuenta',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Nombre
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la cuenta',
                      hintText: 'Ej: Cuenta Bancolombia',
                      prefixIcon: Icon(Icons.account_balance_wallet),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Por favor ingresa un nombre';
                      }
                      if (value.trim().length < 2) {
                        return 'El nombre debe tener al menos 2 caracteres';
                      }
                      return null;
                    },
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Tipo de cuenta
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de cuenta',
                      prefixIcon: Icon(Icons.category),
                      border: OutlineInputBorder(),
                    ),
                    items: _accountTypes.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Row(
                          children: [
                            Text(
                              _accountIcons[entry.key] ?? '💼',
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 8),
                            Text(entry.value),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: isLoading
                        ? null
                        : (value) {
                            setState(() {
                              _selectedType = value!;
                              _selectedIcon = _accountIcons[value] ?? '💼';
                            });
                          },
                  ),
                  const SizedBox(height: 16),

                  // Balance inicial
                  TextFormField(
                    controller: _balanceController,
                    decoration: InputDecoration(
                      labelText: 'Balance inicial',
                      hintText: '0',
                      prefixIcon: const Icon(Icons.attach_money),
                      suffixText: _currency,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa el balance inicial';
                      }
                      final balance =
                          double.tryParse(value.replaceAll(',', ''));
                      if (balance == null || balance < 0) {
                        return 'El balance debe ser un número positivo';
                      }
                      return null;
                    },
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Moneda
                  TextFormField(
                    initialValue: _currency,
                    decoration: const InputDecoration(
                      labelText: 'Moneda',
                      prefixIcon: Icon(Icons.monetization_on),
                      border: OutlineInputBorder(),
                    ),
                    enabled: false,
                  ),
                  const SizedBox(height: 24),

                  // Personalización
                  Text(
                    '🎨 Personalización (Opcional)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Icono actual
                  Row(
                    children: [
                      const Text('Icono: '),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _hexToColor(_selectedColor).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _selectedIcon,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _accountTypes[_selectedType] ?? '',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Selector de color
                  const Text('Color:'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _colors.map((color) {
                      final isSelected = color == _selectedColor;
                      return GestureDetector(
                        onTap: isLoading
                            ? null
                            : () {
                                setState(() {
                                  _selectedColor = color;
                                });
                              },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _hexToColor(color),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.black
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

                  // Botón crear
                  ElevatedButton(
                    onPressed: isLoading ? null : _createAccount,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'CREAR CUENTA',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
