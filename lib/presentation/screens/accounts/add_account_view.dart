import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../bloc/accounts/create_account_bloc.dart';
import '../../bloc/accounts/create_account_event.dart';
import '../../bloc/accounts/create_account_state.dart';
import '../../../injection_container.dart';

class AddAccountView extends StatefulWidget {
  const AddAccountView({super.key});

  @override
  State<AddAccountView> createState() => _AddAccountViewState();
}

class _AddAccountViewState extends State<AddAccountView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  // New controllers
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _seedPhraseController = TextEditingController();
  final _addressController = TextEditingController();
  final _creditLimitController = TextEditingController();

  AccountType _selectedType = AccountType.bank;
  String _selectedCurrency = 'COP';
  String? _selectedSubtype; // savings, checking, debit, credit
  bool _isSpendingAccount = false;

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _seedPhraseController.dispose();
    _addressController.dispose();
    _creditLimitController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final account = Account(
        id: const Uuid().v4(),
        name: _nameController.text,
        type: _selectedType,
        currency: _selectedCurrency,
        balance: double.tryParse(_balanceController.text) ?? 0.0,
        isSpendingAccount: _isSpendingAccount,
        bankName: _selectedType == AccountType.bank
            ? _bankNameController.text
            : null,
        accountNumber: _selectedType == AccountType.bank
            ? _accountNumberController.text
            : null,
        seedPhrase:
            (_selectedType == AccountType.crypto ||
                _selectedType == AccountType.wallet)
            ? _seedPhraseController.text
            : null,
        publicAddress: _selectedType == AccountType.crypto
            ? _addressController.text
            : null,
        creditLimit: _selectedType == AccountType.creditCard
            ? double.tryParse(_creditLimitController.text)
            : null,
        subtype: _selectedSubtype,
      );

      context.read<CreateAccountBloc>().add(CreateAccountSubmitted(account));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CreateAccountBloc>(),
      child: BlocListener<CreateAccountBloc, CreateAccountState>(
        listener: (context, state) {
          if (state is CreateAccountSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cuenta creada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context, true);
          } else if (state is CreateAccountError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'NUEVA CUENTA',
              style: TextStyle(
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('NOMBRE DE LA CUENTA'),
                    _buildTextField(
                      _nameController,
                      'Ej. Mi Cuenta Principal',
                      _getIconForType(_selectedType),
                    ),
                    const SizedBox(height: 32),
                    _buildLabel('TIPO DE CUENTA'),
                    _buildTypeDropdown(),
                    const SizedBox(height: 32),
                    if (_selectedType == AccountType.bank ||
                        _selectedType == AccountType.creditCard) ...[
                      _buildLabel(
                        _selectedType == AccountType.bank
                            ? 'SUBTIPO DE CUENTA'
                            : 'TIPO DE TARJETA',
                      ),
                      _buildSubtypeDropdown(),
                      const SizedBox(height: 32),
                    ],
                    if (_selectedType == AccountType.bank) ...[
                      _buildLabel('NOMBRE DEL BANCO'),
                      _buildTextField(
                        _bankNameController,
                        'Ej. Bancolombia, BBVA...',
                        Icons.account_balance,
                      ),
                      const SizedBox(height: 32),
                      _buildLabel('NÚMERO DE CUENTA'),
                      _buildTextField(
                        _accountNumberController,
                        '000-000000-00',
                        Icons.numbers,
                      ),
                      const SizedBox(height: 32),
                    ],
                    if (_selectedType == AccountType.crypto ||
                        _selectedType == AccountType.wallet) ...[
                      _buildLabel('SEMILLA / CÓDIGO DE RECUPERACIÓN'),
                      _buildTextField(
                        _seedPhraseController,
                        'Pégala aquí si deseas guardarla (opcional)',
                        Icons.vpn_key_outlined,
                      ),
                      const SizedBox(height: 32),
                    ],
                    if (_selectedType == AccountType.crypto) ...[
                      _buildLabel('DIRECCIÓN PÚBLICA'),
                      _buildTextField(
                        _addressController,
                        '0x...',
                        Icons.qr_code_2,
                      ),
                      const SizedBox(height: 32),
                    ],
                    if (_selectedType == AccountType.creditCard) ...[
                      _buildLabel('CUPO DE CRÉDITO'),
                      _buildTextField(
                        _creditLimitController,
                        '0.00',
                        Icons.credit_score_rounded,
                        isNumber: true,
                      ),
                      const SizedBox(height: 32),
                    ],
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('MONEDA'),
                              _buildCurrencyDropdown(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('SALDO INICIAL'),
                              _buildTextField(
                                _balanceController,
                                '0.00',
                                Icons.payments_outlined,
                                isNumber: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildSpendingToggle(),
                    const SizedBox(height: 64),
                    BlocBuilder<CreateAccountBloc, CreateAccountState>(
                      builder: (context, state) {
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: state is CreateAccountLoading
                                ? null
                                : () => _submit(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: state is CreateAccountLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.black,
                                  )
                                : const Text(
                                    'CREAR CUENTA',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
        prefixIcon: Icon(icon, color: Colors.greenAccent, size: 20),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Este campo es obligatorio';
        }
        if (isNumber && double.tryParse(value) == null) {
          return 'Ingresa un número válido';
        }
        return null;
      },
    );
  }

  Widget _buildTypeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<AccountType>(
          value: _selectedType,
          dropdownColor: const Color(0xFF1E1E1E),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.greenAccent,
          ),
          isExpanded: true,
          items: AccountType.values.map((type) {
            String label;
            switch (type) {
              case AccountType.bank:
                label = 'BANCO';
                break;
              case AccountType.wallet:
                label = 'BILLETERA';
                break;
              case AccountType.crypto:
                label = 'CRIPTO';
                break;
              case AccountType.investment:
                label = 'INVERSIÓN';
                break;
              case AccountType.cash:
                label = 'EFECTIVO';
                break;
              case AccountType.creditCard:
                label = 'TARJETA DE CRÉDITO';
                break;
            }
            return DropdownMenuItem(
              value: type,
              child: Text(label, style: const TextStyle(color: Colors.white)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedType = value;
                _selectedSubtype = null; // Reset subtype
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildSubtypeDropdown() {
    List<Map<String, String>> options;
    if (_selectedType == AccountType.bank) {
      options = [
        {'value': 'savings', 'label': 'Ahorros'},
        {'value': 'checking', 'label': 'Corriente'},
      ];
    } else {
      options = [
        {'value': 'debit', 'label': 'Débito'},
        {'value': 'credit', 'label': 'Crédito'},
      ];
    }

    // Default selection if null
    _selectedSubtype ??= options[0]['value'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSubtype,
          dropdownColor: const Color(0xFF1E1E1E),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.greenAccent,
          ),
          isExpanded: true,
          items: options.map((opt) {
            return DropdownMenuItem(
              value: opt['value'],
              child: Text(
                opt['label']!,
                style: const TextStyle(color: Colors.white),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedSubtype = value);
            }
          },
        ),
      ),
    );
  }

  Widget _buildCurrencyDropdown() {
    List<String> currencies;
    if (_selectedType == AccountType.crypto) {
      currencies = ['USDT', 'BTC', 'ETH', 'SOL', 'USDC', 'ADA'];
    } else {
      currencies = ['COP', 'USD', 'EUR', 'MXN', 'BRL'];
    }

    // Ensure selected currency is valid for the list
    if (!currencies.contains(_selectedCurrency)) {
      _selectedCurrency = currencies[0];
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCurrency,
          dropdownColor: const Color(0xFF1E1E1E),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.greenAccent,
          ),
          isExpanded: true,
          items: currencies.map((curr) {
            return DropdownMenuItem(
              value: curr,
              child: Text(curr, style: const TextStyle(color: Colors.white)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedCurrency = value);
            }
          },
        ),
      ),
    );
  }

  IconData _getIconForType(AccountType type) {
    switch (type) {
      case AccountType.bank:
        return Icons.account_balance;
      case AccountType.wallet:
        return Icons.account_balance_wallet_outlined;
      case AccountType.crypto:
        return Icons.currency_bitcoin;
      case AccountType.investment:
        return Icons.trending_up;
      case AccountType.cash:
        return Icons.payments_outlined;
      case AccountType.creditCard:
        return Icons.credit_card_rounded;
    }
  }

  Widget _buildSpendingToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'ES CUENTA DE GASTO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Switch(
            value: _isSpendingAccount,
            onChanged: (value) => setState(() => _isSpendingAccount = value),
            activeThumbColor: Colors.greenAccent,
            activeTrackColor: Colors.greenAccent.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}
