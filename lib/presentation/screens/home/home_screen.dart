import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/di/injection_container.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_event.dart';
import '../../bloc/user/user_state.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_event.dart';
import '../../bloc/account/account_state.dart';
import '../../bloc/transaction/transaction_bloc.dart';
import '../../bloc/transaction/transaction_event.dart';
import '../../bloc/transaction/transaction_state.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/account_card.dart';
import '../../widgets/month_summary_card.dart';
import '../../widgets/transaction_list_item.dart';
import '../account/create_account_screen.dart';

/// Main Dashboard Screen
class HomeScreen extends StatelessWidget {
  /// Constructor
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<UserBloc>()..add(const GetCurrentUserEvent()),
        ),
        BlocProvider(
          create: (_) => sl<AccountBloc>(),
        ),
        BlocProvider(
          create: (_) => sl<TransactionBloc>(),
        ),
      ],
      child: const HomeView(),
    );
  }
}

/// View content for Home
class HomeView extends StatefulWidget {
  /// Constructor
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      final userId = userState.user.id!;

      // Cargar cuentas
      context.read<AccountBloc>().add(GetUserAccountsEvent(userId: userId));

      // Balance Total se calculará de las cuentas cargadas

      // Cargar transacciones del mes actual
      final now = DateTime.now();
      context.read<TransactionBloc>().add(
            GetMonthlyTransactionsEvent(
              userId: userId,
              year: now.year,
              month: now.month,
            ),
          );

      // Calcular gastos del mes
      context.read<TransactionBloc>().add(
            CalculateMonthlyExpensesEvent(
              userId: userId,
              year: now.year,
              month: now.month,
            ),
          );
    }
  }

  void _refreshData() {
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            if (state is UserLoaded) {
              return Text('Hola, ${state.user.fullName.split(' ')[0]}');
            }
            return const Text('MisFinanzas Personal');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Ir a settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings próximamente')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Balance Total
              BlocBuilder<AccountBloc, AccountState>(
                builder: (context, state) {
                  if (state is TotalBalanceLoaded) {
                    return BlocBuilder<UserBloc, UserState>(
                      builder: (context, userState) {
                        final currency = userState is UserLoaded
                            ? userState.user.currency
                            : 'COP';
                        return BalanceCard(
                          balance: state.totalBalance,
                          currency: currency,
                        );
                      },
                    );
                  }
                  return const BalanceCard(balance: 0, currency: 'COP');
                },
              ),
              const SizedBox(height: 24),

              // Mis Cuentas
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mis Cuentas',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: Ver todas las cuentas
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Gestión de cuentas próximamente'),
                        ),
                      );
                    },
                    child: const Text('Ver todas'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BlocBuilder<AccountBloc, AccountState>(
                builder: (context, state) {
                  if (state is AccountsLoaded) {
                    if (state.accounts.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No tienes cuentas',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Crea tu primera cuenta para comenzar',
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  final result = await Navigator.of(context)
                                      .push<Map<String, dynamic>>(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          BlocBuilder<UserBloc, UserState>(
                                        builder: (context, state) {
                                          final currency = state is UserLoaded
                                              ? state.user.currency
                                              : 'COP';
                                          return CreateAccountScreen(
                                              currency: currency);
                                        },
                                      ),
                                    ),
                                  );

                                  if (result != null && mounted) {
                                    // Crear la cuenta con los datos retornados
                                    final userState =
                                        context.read<UserBloc>().state;
                                    if (userState is UserLoaded) {
                                      context.read<AccountBloc>().add(
                                            CreateAccountEvent(
                                              userId: userState.user.id!,
                                              name: result['name'] as String,
                                              type: result['type'] as String,
                                              initialBalance:
                                                  result['initialBalance']
                                                      as double,
                                              currency:
                                                  result['currency'] as String,
                                              icon: result['icon'] as String,
                                              color: result['color'] as String,
                                            ),
                                          );

                                      // Esperar a que se cree y recargar
                                      await Future.delayed(
                                          const Duration(milliseconds: 500));
                                      _refreshData();
                                    }
                                  }
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Crear Cuenta'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.accounts.length,
                        itemBuilder: (context, index) {
                          final account = state.accounts[index];
                          return AccountCard(account: account);
                        },
                      ),
                    );
                  }

                  if (state is AccountLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 24),

              // Resumen del mes
              Text(
                'Este Mes',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              BlocBuilder<TransactionBloc, TransactionState>(
                builder: (context, state) {
                  double expenses = 0;
                  double income = 0;

                  if (state is MonthlyExpensesCalculated) {
                    expenses = state.totalExpenses;
                  }

                  return BlocBuilder<UserBloc, UserState>(
                    builder: (context, userState) {
                      final currency = userState is UserLoaded
                          ? userState.user.currency
                          : 'COP';

                      return Row(
                        children: [
                          Expanded(
                            child: MonthSummaryCard(
                              title: 'Gastos',
                              amount: expenses,
                              currency: currency,
                              icon: Icons.trending_down,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: MonthSummaryCard(
                              title: 'Ingresos',
                              amount: income,
                              currency: currency,
                              icon: Icons.trending_up,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),

              // Transacciones recientes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Transacciones Recientes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: Ver todas las transacciones
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lista de transacciones próximamente'),
                        ),
                      );
                    },
                    child: const Text('Ver todas'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BlocBuilder<TransactionBloc, TransactionState>(
                builder: (context, state) {
                  if (state is MonthlyTransactionsLoaded) {
                    if (state.transactions.isEmpty) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No hay transacciones',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tus transacciones aparecerán aquí',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Mostrar solo las últimas 5
                    final recentTransactions =
                        state.transactions.take(5).toList();

                    return Column(
                      children: recentTransactions.map((transaction) {
                        return TransactionListItem(transaction: transaction);
                      }).toList(),
                    );
                  }

                  if (state is TransactionLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: BlocBuilder<AccountBloc, AccountState>(
        builder: (context, state) {
          // Verificar si hay cuentas
          final hasCuentas =
              state is AccountsLoaded && state.accounts.isNotEmpty;

          return FloatingActionButton.extended(
            onPressed: () async {
              if (!hasCuentas) {
                // Si no hay cuentas, ir a crear cuenta
                final userState = context.read<UserBloc>().state;
                final currency =
                    userState is UserLoaded ? userState.user.currency : 'COP';

                final result =
                    await Navigator.of(context).push<Map<String, dynamic>>(
                  MaterialPageRoute(
                    builder: (_) => CreateAccountScreen(currency: currency),
                  ),
                );

                if (result != null && mounted) {
                  // Mismo código de arriba
                  final currentUserState = context.read<UserBloc>().state;
                  if (currentUserState is UserLoaded) {
                    context.read<AccountBloc>().add(
                          CreateAccountEvent(
                            userId: currentUserState.user.id!,
                            name: result['name'] as String,
                            type: result['type'] as String,
                            initialBalance: result['initialBalance'] as double,
                            currency: result['currency'] as String,
                            icon: result['icon'] as String,
                            color: result['color'] as String,
                          ),
                        );

                    await Future.delayed(const Duration(milliseconds: 500));
                    _refreshData();
                  }
                }
              } else {
                // Si hay cuentas, crear transacción
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Crear transacción próximamente'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.add),
            label: Text(hasCuentas ? 'Nueva Transacción' : 'Crear Cuenta'),
          );
        },
      ),
    );
  }
}
