import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';
import '../../bloc/account/account_bloc.dart';

/// Screen for creating a new account
/// Screen for creating a new account
class CreateAccountScreen extends StatelessWidget {
  /// The currency code to use
  final String currency;

  /// Constructor
  const CreateAccountScreen({
    super.key,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountBloc>(),
      child: CreateAccountView(currency: currency),
    );
  }
}

/// View content for Create Account
class CreateAccountView extends StatefulWidget {
  /// The currency code
  final String currency;

  /// Constructor
  const CreateAccountView({
    super.key,
    required this.currency,
  });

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
  late String _currency;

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
    _currency = widget.currency;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _createAccount() {
    if (_formKey.currentState!.validate()) {
      final navigator = Navigator.of(context);

      final balance = double.tryParse(
            _balanceController.text.replaceAll(',', ''),
          ) ??
          0;

      // Retornar los datos para que HomeScreen cree la cuenta
      navigator.pop({
        'name': _nameController.text.trim(),
        'type': _selectedType,
        'initialBalance': balance,
        'currency': _currency,
        'icon': _selectedIcon,
        'color': _selectedColor,
      });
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
      body: SingleChildScrollView(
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
                key: const Key('create_account_name'),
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
              ),
              const SizedBox(height: 16),

              // Tipo de cuenta
              DropdownButtonFormField<String>(
                key: const Key('create_account_type'),
                // ignore: deprecated_member_use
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
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                    _selectedIcon = _accountIcons[value] ?? '💼';
                  });
                },
              ),
              const SizedBox(height: 16),

              // Balance inicial
              TextFormField(
                key: const Key('create_account_balance'),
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
                  final balance = double.tryParse(value.replaceAll(',', ''));
                  if (balance == null || balance < 0) {
                    return 'El balance debe ser un número positivo';
                  }
                  return null;
                },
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
                      color: _hexToColor(_selectedColor).withValues(alpha: 0.1),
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
                    onTap: () {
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
                          color: isSelected ? Colors.black : Colors.transparent,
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
                key: const Key('create_account_submit'),
                onPressed: _createAccount,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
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
      ),
    );
  }
}
