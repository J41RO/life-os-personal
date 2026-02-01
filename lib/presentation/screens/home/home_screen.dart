import 'package:flutter/material.dart';
import 'package:life_os_finance/presentation/screens/home/dashboard_view.dart';
import 'package:life_os_finance/presentation/screens/home/net_worth_hub_screen.dart';
import 'package:life_os_finance/presentation/screens/settings/settings_screen.dart';
import 'package:life_os_finance/presentation/screens/budget/budget_overview_view.dart';
import 'package:life_os_finance/presentation/widgets/update_indicator.dart';
import 'package:life_os_finance/data/services/update_service.dart';
import '../../../injection_container.dart' as di;
import 'package:package_info_plus/package_info_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _appVersion = 'v...';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _appVersion = 'v${info.version}';
      });
    }
  }

  List<Widget> get _views => [
    const DashboardView(),
    const NetWorthHubScreen(),
    const Center(child: Text('Movimientos')),
    const BudgetOverviewView(),
    const Center(child: Text('Perfil')),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      body: Row(
        children: [
          // Sidebar (NavigationRail)
          NavigationRail(
            extended: isWide,
            minExtendedWidth: 200,
            backgroundColor: Theme.of(context).colorScheme.surface,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            leading: isWide
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 8,
                    ),
                    child: Text(
                      'LIFE OS',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.primary,
                        letterSpacing: 2,
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Icon(
                      Icons.auto_graph_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
            trailing: Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings_outlined),
                    tooltip: 'Configuración',
                  ),
                  const SizedBox(height: 8),
                  // Indicador de actualización no invasivo
                  UpdateIndicator(updateService: di.sl<UpdateService>()),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _appVersion,
                          style: TextStyle(
                            fontSize: 10,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.5),
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'BETA',
                            style: TextStyle(
                              fontSize: 8,
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.account_balance_outlined),
                selectedIcon: Icon(Icons.account_balance),
                label: Text('Patrimonio'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.swap_horiz),
                selectedIcon: Icon(Icons.swap_horiz_rounded),
                label: Text('Flujos'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.pie_chart_outline),
                selectedIcon: Icon(Icons.pie_chart),
                label: Text('Presupuesto'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: Text('Perfil'),
              ),
            ],
          ),
          // Divider vertical sutil
          VerticalDivider(
            thickness: 1,
            width: 1,
            color: Theme.of(
              context,
            ).colorScheme.outline.withValues(alpha: 0.05),
          ),
          // Contenido Principal
          Expanded(child: _views[_selectedIndex]),
        ],
      ),
    );
  }
}
