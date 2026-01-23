import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../core/di/injection_container.dart'; // Removed unused import
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_event.dart';
import '../../bloc/account/account_state.dart';
import '../../../domain/entities/account_entity.dart';

/// Screen for creating or editing an account
class CreateAccountScreen extends StatelessWidget {
  /// The currency code
  final String currency;

  /// Account to edit (if any)
  final AccountEntity? accountToEdit;

  /// Whether we are in edit mode
  final bool isEditMode;

  /// User ID is required for creating an account if not in edit mode
  final int? userId;

  /// Constructor
  const CreateAccountScreen({
    super.key,
    required this.currency,
    this.accountToEdit,
    this.isEditMode = false,
    this.userId,
  });

  @override
  Widget build(BuildContext context) {
    // If logic: If we have an existing bloc (from provider), use it.
    // However, since we might navigate from Home (new bloc via factory) or Details (existing),
    // and we want to perform operations.
    // The safest way is to wrap in BlocConsumer.
    // If navigating from Home, no AccountBloc is passed in the context by default unless we wrap it.
    // HomeScreen currently wraps specific routes.
    // We will assume the parent provides the Bloc. Or we provide one.
    // Ideally, HomeScreen should provide the Main AccountBloc.
    // If not provided, we create one (but that won't update the list in Home automatically unless we return true).

    // Check if AccountBloc is available in context
    try {
      context.read<AccountBloc>();
    } catch (_) {
      // If not available, we should probably wrap it.
      // But we can't wrap "this" inside "this".
      // The caller is responsible for providing the Bloc.
      // HomeScreen generally provides it via MultiBlocProvider at root?
      // No, HomeScreen wraps HomeView in MultiBlocProvider.
      // Navigation pushes a NEW route. The new route does NOT inherit the providers unless we pass them.
      // So HomeScreen MUST pass the bloc.
    }

    return BlocConsumer<AccountBloc, AccountState>(
      listener: (context, state) {
        if (state is AccountCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cuenta creada exitosamente')),
          );
          Navigator.pop(context, true); // Return true to trigger refresh
        } else if (state is AccountUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cuenta actualizada exitosamente')),
          );
          Navigator.pop(context, true);
        } else if (state is AccountError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return CreateAccountView(
          currency: currency,
          accountToEdit: accountToEdit,
          isEditMode: isEditMode,
          userId: userId,
        );
      },
    );
  }
}

/// View content for Create/Edit Account
class CreateAccountView extends StatefulWidget {
  /// The currency code
  final String currency;

  /// The account to edit (optional)
  final AccountEntity? accountToEdit;

  /// Whether we are in edit mode
  final bool isEditMode;

  /// The user ID (optional)
  final int? userId;

  /// Constructor
  const CreateAccountView({
    super.key,
    required this.currency,
    this.accountToEdit,
    this.isEditMode = false,
    this.userId,
  });

  @override
  State<CreateAccountView> createState() => _CreateAccountViewState();
}

class _CreateAccountViewState extends State<CreateAccountView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _balanceController;

  late String _selectedType;
  late String _selectedIcon;
  late String _selectedColor;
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

    if (widget.isEditMode && widget.accountToEdit != null) {
      final account = widget.accountToEdit!;
      _nameController = TextEditingController(text: account.name);
      _balanceController = TextEditingController(
          text: account.initialBalance.toStringAsFixed(0));
      _selectedType = account.type;
      _selectedIcon = account.icon ?? _accountIcons[account.type] ?? '🏦';
      _selectedColor = account.color ?? '#2196F3';
    } else {
      _nameController = TextEditingController();
      _balanceController = TextEditingController(text: '0');
      _selectedType = 'bank';
      _selectedIcon = '🏦';
      _selectedColor = '#2196F3';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Color _hexToColor(String hexString) {
    try {
      var hex = hexString.replaceFirst('#', '');
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final balance = double.tryParse(
            _balanceController.text.replaceAll(',', ''),
          ) ??
          0;

      if (widget.isEditMode && widget.accountToEdit != null) {
        // Edit Mode
        final updatedAccount = widget.accountToEdit!.copyWith(
          name: _nameController.text.trim(),
          type: _selectedType,
          initialBalance: balance,
          icon: _selectedIcon,
          color: _selectedColor,
          // Currency usually not changeable
        );
        context.read<AccountBloc>().add(
              UpdateAccountEvent(
                account: updatedAccount,
                userId: widget.accountToEdit!.userId,
              ),
            );
      } else {
        // Create Mode
        if (widget.userId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Error: User ID required for creation')),
          );
          return;
        }

        context.read<AccountBloc>().add(
              CreateAccountEvent(
                userId: widget.userId!,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Editar Cuenta' : 'Nueva Cuenta'),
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
                // Enabled even in Edit Mode as per requirement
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
              DropdownButtonFormField<String>(
                key: const Key('create_account_currency_dropdown'),
                initialValue: _currency,
                decoration: const InputDecoration(
                  labelText: 'Moneda',
                  prefixIcon: Icon(Icons.monetization_on),
                  border: OutlineInputBorder(),
                ),
                items: ['COP', 'USD', 'EUR', 'MXN', 'ARS', 'CLP', 'PEN', 'BRL']
                    .map((currency) {
                  return DropdownMenuItem(
                    value: currency,
                    child: Text(currency),
                  );
                }).toList(),
                onChanged: widget.isEditMode
                    ? null // Disable changing currency in edit mode
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _currency = value;
                          });
                        }
                      },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Selecciona una moneda';
                  }
                  return null;
                },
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

              // Botón crear/guardar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('create_account_submit'),
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    widget.isEditMode ? 'GUARDAR CAMBIOS' : 'CREAR CUENTA',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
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
