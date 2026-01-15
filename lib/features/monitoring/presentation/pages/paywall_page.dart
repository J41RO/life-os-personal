import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_finance/core/di/injection_container.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_bloc.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_event.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_state.dart';

class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key});

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('PaywallPage: App resumed, checking license status...');
      context.read<LicenseBloc>().add(CheckLicenseStatus());
    }
  }

  // 1. Definition of Latam Countries
  final List<String> latamCountries = const [
    'AR',
    'BO',
    'BR',
    'CL',
    'CO',
    'CR',
    'CU',
    'DO',
    'EC',
    'SV',
    'GT',
    'HN',
    'MX',
    'NI',
    'PA',
    'PY',
    'PE',
    'UY',
    'VE'
  ];

  @override
  Widget build(BuildContext context) {
    // 2. Detect User Country
    // View.of(context) requires Flutter 3.10+, if checking compatibility.
    // PlatformDispatcher.instance is safer if no view context is strictly needed yet,
    // but using View lookup is "proper" way now.
    // Fallback to 'US' for safety.
    final String countryCode =
        View.of(context).platformDispatcher.locale.countryCode ?? 'US';

    // 3. Determine if Latam
    final bool isLatam = latamCountries.contains(countryCode.toUpperCase());

    // 4. Define Prices
    final prices = isLatam
        ? {
            // PRECIOS LATAM
            'monthly': '\$6.99 / mes',
            'yearly': '\$70.00 / año',
            'life_basic': '\$150.00',
            'life_pro': '\$300.00'
          }
        : {
            // PRECIOS GLOBAL
            'monthly': '\$9.99 / mes',
            'yearly': '\$100.00 / año',
            'life_basic': '\$300.00',
            'life_pro': '\$500.00'
          };

    return BlocProvider.value(
      value: sl<LicenseBloc>(),
      child: BlocListener<LicenseBloc, LicenseState>(
        listener: (context, state) {
          if (state is LicenseLoaded && state.status.isPro) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('¡Gracias por tu compra! Licencia activada.'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop(); // Close paywall on success
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Elige tu Plan'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: Colors.black,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Desbloquea todo el potencial',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  // CARD 1: Monthly
                  _buildPlanCard(
                    context,
                    title: 'Suscripción Mensual',
                    price: prices['monthly']!,
                    description: 'Flexible. Cancela cuando quieras.',
                    planKey: 'sub_monthly',
                    color: Colors.blue.shade100,
                  ),
                  const SizedBox(height: 12),
                  // CARD 2: Yearly (NEW)
                  _buildPlanCard(
                    context,
                    title: 'Plan Anual',
                    price: prices['yearly']!,
                    description: 'Ahorra comparado con el mensual.',
                    planKey: 'sub_yearly',
                    color: Colors.purple.shade100,
                    isPopular:
                        true, // Reusing isPopular style for "Best Value" visual pop
                    badgeText: 'MEJOR VALOR',
                  ),
                  const SizedBox(height: 12),
                  // CARD 3: Lifetime Basic
                  _buildPlanCard(
                    context,
                    title: 'Licencia de Por Vida (Basic)',
                    price: prices['life_basic']!,
                    description: 'Un solo pago. Sin actualizaciones v2.0.',
                    planKey: 'life_basic',
                    color: Colors.green.shade100,
                  ),
                  const SizedBox(height: 12),
                  // CARD 4: Lifetime PRO
                  _buildPlanCard(
                    context,
                    title: 'Lifetime PRO',
                    price: prices['life_pro']!,
                    description: 'Updates perpetuos y soporte VIP.',
                    planKey: 'life_pro',
                    color: Colors.orange.shade100,
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Verificando compras...'),
                        ),
                      );
                      context.read<LicenseBloc>().add(CheckLicenseStatus());
                    },
                    child: const Text(
                      'Restaurar Compras',
                      style: TextStyle(decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String title,
    required String price,
    required String description,
    required String planKey,
    required Color color,
    bool isPopular = false,
    String? badgeText,
  }) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isPopular
            ? const BorderSide(color: Colors.orange, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          context.read<LicenseBloc>().add(PurchasePlan(planKey));
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isPopular)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badgeText ?? 'MÁS POPULAR',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    price,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(description),
            ],
          ),
        ),
      ),
    );
  }
}
