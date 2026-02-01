import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_os_finance/presentation/bloc/asset/asset_cubit.dart';
import 'package:life_os_finance/presentation/bloc/asset/asset_state.dart';
import 'package:life_os_finance/presentation/bloc/debt/debt_cubit.dart';
import 'package:life_os_finance/presentation/bloc/debt/debt_state.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_bloc.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_event.dart';
import 'package:life_os_finance/presentation/bloc/dashboard/dashboard_state.dart';
import 'package:life_os_finance/injection_container.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:uuid/uuid.dart';

/// Hub Central de Patrimonio (Activos y Pasivos).
/// Unifica la gestión de Cuentas, Bienes y Deudas en una sola interfaz tabular.
class NetWorthHubScreen extends StatelessWidget {
  const NetWorthHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<AssetCubit>()..loadAssets()),
        BlocProvider(create: (context) => sl<DebtCubit>()..loadDebts()),
        // Usamos el DashboardBloc existente para las cuentas
        BlocProvider(
          create: (context) => sl<DashboardBloc>()..add(LoadDashboardData()),
        ),
      ],
      child: const _NetWorthHubView(),
    );
  }
}

class _NetWorthHubView extends StatelessWidget {
  const _NetWorthHubView();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mi Patrimonio'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.account_balance), text: 'Cuentas'),
              Tab(icon: Icon(Icons.inventory_2), text: 'Activos'),
              Tab(icon: Icon(Icons.money_off), text: 'Deudas'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_AccountsTabView(), _AssetsTabView(), _DebtsTabView()],
        ),
      ),
    );
  }
}

/// --- TAB: CUENTAS ---
class _AccountsTabView extends StatelessWidget {
  const _AccountsTabView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is DashboardLoaded) {
          final accounts = state.summary.accounts;
          if (accounts.isEmpty) {
            return const Center(child: Text('No tienes cuentas registradas.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.blue,
                  ),
                  title: Text(account.name),
                  subtitle: Text(account.type.name),
                  trailing: Text(
                    '\$${account.balance.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

/// --- TAB: ACTIVOS ---
class _AssetsTabView extends StatelessWidget {
  const _AssetsTabView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AssetCubit, AssetState>(
        builder: (context, state) {
          if (state is AssetLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AssetLoaded) {
            if (state.assets.isEmpty) {
              return const Center(child: Text('No hay activos registrados.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.assets.length,
              itemBuilder: (context, index) {
                final asset = state.assets[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.diamond, color: Colors.amber),
                    title: Text(asset.name),
                    subtitle: Text(asset.type.displayName),
                    trailing: Text(
                      '\$${asset.estimatedValue.toStringAsFixed(0)}',
                    ),
                    onLongPress: () =>
                        context.read<AssetCubit>().removeAsset(asset.id),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () => _showAddAssetDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddAssetDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<AssetCubit>(),
        child: const _AddAssetForm(),
      ),
    );
  }
}

/// --- TAB: DEUDAS ---
class _DebtsTabView extends StatelessWidget {
  const _DebtsTabView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<DebtCubit, DebtState>(
        builder: (context, state) {
          if (state is DebtLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DebtLoaded) {
            if (state.debts.isEmpty) {
              return const Center(child: Text('No hay deudas registradas.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.debts.length,
              itemBuilder: (context, index) {
                final debt = state.debts[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.credit_card, color: Colors.red),
                    title: Text(debt.name),
                    subtitle: Text(debt.type.displayName),
                    trailing: Text(
                      '\$${debt.remainingAmount.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.red),
                    ),
                    onLongPress: () =>
                        context.read<DebtCubit>().removeDebt(debt.id),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () => _showAddDebtDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDebtDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<DebtCubit>(),
        child: const _AddDebtFormInternal(), // Usamos una versión adaptada
      ),
    );
  }
}

// Implementación rápida de formularios para el Hub
class _AddAssetForm extends StatefulWidget {
  const _AddAssetForm();
  @override
  State<_AddAssetForm> createState() => _AddAssetFormState();
}

class _AddAssetFormState extends State<_AddAssetForm> {
  final _name = TextEditingController();
  final _value = TextEditingController();
  AssetType _type = AssetType.other;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nuevo Activo',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
          DropdownButtonFormField<AssetType>(
            initialValue: _type,
            items: AssetType.values
                .map(
                  (e) => DropdownMenuItem(value: e, child: Text(e.displayName)),
                )
                .toList(),
            onChanged: (v) => setState(() => _type = v!),
          ),
          TextField(
            controller: _value,
            decoration: const InputDecoration(labelText: 'Valor Estimado'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              final asset = Asset(
                id: const Uuid().v4(),
                name: _name.text,
                type: _type,
                estimatedValue: double.parse(_value.text),
                currency: 'USD',
              );
              context.read<AssetCubit>().addAsset(asset);
              Navigator.pop(context);
            },
            child: const Text('Guardar Activo'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Reutilizamos la lógica del formulario de deuda pero simplificado para el hub
class _AddDebtFormInternal extends StatefulWidget {
  const _AddDebtFormInternal();
  @override
  State<_AddDebtFormInternal> createState() => _AddDebtFormInternalState();
}

class _AddDebtFormInternalState extends State<_AddDebtFormInternal> {
  final _name = TextEditingController();
  final _total = TextEditingController();
  final _remaining = TextEditingController();
  LiabilityType _type = LiabilityType.other;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nueva Deuda',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
          DropdownButtonFormField<LiabilityType>(
            initialValue: _type,
            items: LiabilityType.values
                .map(
                  (e) => DropdownMenuItem(value: e, child: Text(e.displayName)),
                )
                .toList(),
            onChanged: (v) => setState(() => _type = v!),
          ),
          TextField(
            controller: _total,
            decoration: const InputDecoration(labelText: 'Monto Total'),
            keyboardType: TextInputType.number,
          ),
          TextField(
            controller: _remaining,
            decoration: const InputDecoration(labelText: 'Saldo Actual'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              final debt = Liability(
                id: const Uuid().v4(),
                name: _name.text,
                type: _type,
                totalAmount: double.parse(_total.text),
                remainingAmount: double.parse(_remaining.text),
                currency: 'USD',
              );
              context.read<DebtCubit>().addDebt(debt);
              Navigator.pop(context);
            },
            child: const Text('Guardar Deuda'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
