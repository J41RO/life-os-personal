import 'package:flutter/material.dart';

/// Screen for selecting base currency during onboarding.
///
/// Allows users to choose their preferred currency for the app.
/// Supports: COP, USD, EUR, GBP, MXN, ARS, CLP, PEN, BRL
class CurrencySelectionScreen extends StatefulWidget {
  const CurrencySelectionScreen({super.key});

  @override
  State<CurrencySelectionScreen> createState() =>
      _CurrencySelectionScreenState();
}

class _CurrencySelectionScreenState extends State<CurrencySelectionScreen> {
  String? _selectedCurrency;

  final List<Map<String, String>> _currencies = [
    {'code': 'COP', 'name': 'Peso Colombiano', 'symbol': '\$', 'flag': '🇨🇴'},
    {
      'code': 'USD',
      'name': 'Dólar Estadounidense',
      'symbol': '\$',
      'flag': '🇺🇸'
    },
    {'code': 'EUR', 'name': 'Euro', 'symbol': '€', 'flag': '🇪🇺'},
    {'code': 'GBP', 'name': 'Libra Esterlina', 'symbol': '£', 'flag': '🇬🇧'},
    {'code': 'MXN', 'name': 'Peso Mexicano', 'symbol': '\$', 'flag': '🇲🇽'},
    {'code': 'ARS', 'name': 'Peso Argentino', 'symbol': '\$', 'flag': '🇦🇷'},
    {'code': 'CLP', 'name': 'Peso Chileno', 'symbol': '\$', 'flag': '🇨🇱'},
    {'code': 'PEN', 'name': 'Sol Peruano', 'symbol': 'S/', 'flag': '🇵🇪'},
    {'code': 'BRL', 'name': 'Real Brasileño', 'symbol': 'R\$', 'flag': '🇧🇷'},
  ];

  void _continue() {
    if (_selectedCurrency == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una moneda'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Get arguments passed from previous screen
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    // Navigate to PIN creation with all user data
    Navigator.pushReplacementNamed(
      context,
      '/pin-creation',
      arguments: {
        ...args,
        'currency': _selectedCurrency,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecciona tu moneda'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.attach_money,
                    size: 64,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Elige tu moneda base',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Podrás cambiarla más tarde en configuración',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Currency List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _currencies.length,
                itemBuilder: (context, index) {
                  final currency = _currencies[index];
                  final isSelected = _selectedCurrency == currency['code'];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: isSelected
                        ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                        : null,
                    child: ListTile(
                      leading: Text(
                        currency['flag']!,
                        style: const TextStyle(fontSize: 32),
                      ),
                      title: Text(
                        currency['name']!,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle:
                          Text('${currency['code']} (${currency['symbol']})'),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_circle,
                              color: Theme.of(context).primaryColor,
                            )
                          : const Icon(Icons.radio_button_unchecked),
                      onTap: () {
                        setState(() {
                          _selectedCurrency = currency['code'];
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            // Continue Button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selectedCurrency != null ? _continue : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continuar',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
