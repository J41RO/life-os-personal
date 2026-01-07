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
import '../category/categories_list_screen.dart';
import '../transaction/transactions_list_screen.dart';
import '../transaction/create_transaction_screen.dart';
import '../transaction/transaction_details_screen.dart';
import '../settings/settings_screen.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/category/category_bloc.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../budget/budgets_list_screen.dart';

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
        BlocProvider(
          create: (_) => sl<BudgetBloc>(),
        ),
        BlocProvider(
          create: (_) => sl<CategoryBloc>(),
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
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserLoaded) {
          _loadData();
        }
      },
      child: Scaffold(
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
              icon: const Icon(Icons.category),
              onPressed: () {
                final userBloc = context.read<UserBloc>();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: userBloc,
                      child: const CategoriesListScreen(),
                    ),
                  ),
                );
              },
              tooltip: 'Categorías',
            ),
            IconButton(
              icon: const Icon(Icons.account_balance_wallet),
              onPressed: () {
                final userBloc = context.read<UserBloc>();
                final budgetBloc = context.read<BudgetBloc>();
                final categoryBloc = context.read<CategoryBloc>();

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider.value(value: userBloc),
                        BlocProvider.value(value: budgetBloc),
                        BlocProvider.value(value: categoryBloc),
                      ],
                      child: const BudgetsListScreen(),
                    ),
                  ),
                );
              },
              tooltip: 'Presupuestos',
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                final userBloc = context.read<UserBloc>();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: userBloc,
                      child: const SettingsScreen(),
                    ),
                  ),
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
                    double totalBalance = 0;
                    if (state is AccountsLoaded) {
                      totalBalance = state.accounts.fold(
                        0,
                        (sum, account) => sum + account.balance,
                      );
                    } else if (state is TotalBalanceLoaded) {
                      totalBalance = state.totalBalance;
                    }

                    return BlocBuilder<UserBloc, UserState>(
                      builder: (context, userState) {
                        final currency = userState is UserLoaded
                            ? userState.user.currency
                            : 'COP';
                        return BalanceCard(
                          balance: totalBalance,
                          currency: currency,
                        );
                      },
                    );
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
                                  key: const Key('home_empty_create_btn'),
                                  onPressed: () async {
                                    final userState =
                                        context.read<UserBloc>().state;
                                    final currency = userState is UserLoaded
                                        ? userState.user.currency
                                        : 'COP';

                                    final result = await Navigator.of(context)
                                        .push<Map<String, dynamic>>(
                                      MaterialPageRoute(
                                        builder: (_) => CreateAccountScreen(
                                            currency: currency),
                                      ),
                                    );

                                    if (result != null && context.mounted) {
                                      // Crear la cuenta con los datos retornados
                                      // ignore: use_build_context_synchronously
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
                                                currency: result['currency']
                                                    as String,
                                                icon: result['icon'] as String,
                                                color:
                                                    result['color'] as String,
                                              ),
                                            );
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
                        height: 170,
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
                                amount: state.monthlyExpenses,
                                currency: currency,
                                icon: Icons.trending_down,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: MonthSummaryCard(
                                title: 'Ingresos',
                                amount: state.monthlyIncome,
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
                        // Capture existing Blocs to pass to the new route
                        final userBloc = context.read<UserBloc>();
                        final transactionBloc = context.read<TransactionBloc>();

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider.value(value: userBloc),
                                BlocProvider.value(value: transactionBloc),
                              ],
                              child: const TransactionsListScreen(),
                            ),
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
                    final recentTransactions =
                        state.transactions.take(5).toList();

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
                            ],
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: recentTransactions.map((transaction) {
                        return BlocBuilder<UserBloc, UserState>(
                          builder: (context, userState) {
                            final currency = userState is UserLoaded
                                ? userState.user.currency
                                : 'COP';
                            return TransactionListItem(
                              transaction: transaction,
                              currency: currency,
                              onTap: () =>
                                  _navigateToDetails(context, transaction),
                            );
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: BlocBuilder<AccountBloc, AccountState>(
          builder: (context, accountState) {
            final hasCuentas = accountState is AccountsLoaded &&
                accountState.accounts.any((a) => a.isActive);

            return FloatingActionButton.extended(
              onPressed: () async {
                if (!hasCuentas) {
                  final userBloc = context.read<UserBloc>(); // Capture
                  final accountBloc = context.read<AccountBloc>(); // Capture
                  final userState = userBloc.state;

                  if (userState is UserLoaded) {
                    final result =
                        await Navigator.of(context).push<Map<String, dynamic>>(
                      MaterialPageRoute(
                        builder: (_) => CreateAccountScreen(
                          currency: userState.user.currency,
                        ),
                      ),
                    );

                    if (result != null && context.mounted) {
                      // Crear la cuenta con los datos retornados
                      // ignore: use_build_context_synchronously
                      accountBloc.add(
                        CreateAccountEvent(
                          userId: userState.user.id!,
                          name: result['name'] as String,
                          type: result['type'] as String,
                          initialBalance: result['initialBalance'] as double,
                          currency: result['currency'] as String,
                          icon: result['icon'] as String,
                          color: result['color'] as String,
                        ),
                      );
                    }
                  }
                } else {
                  // Navegar a crear transacción
                  final userBloc = context.read<UserBloc>();
                  final result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: userBloc,
                        child: const CreateTransactionScreen(),
                      ),
                    ),
                  );

                  if (result == true && mounted) {
                    _refreshData();
                  }
                }
              },
              icon: const Icon(Icons.add),
              label: Text(hasCuentas ? 'Nueva Transacción' : 'Crear Cuenta'),
            );
          },
        ),
      ),
    );
  }

  Future<void> _navigateToDetails(
      BuildContext context, TransactionEntity transaction) async {
    final userBloc = context.read<UserBloc>();
    final transactionBloc = context.read<TransactionBloc>();

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: userBloc),
            BlocProvider.value(value: transactionBloc),
          ],
          child: TransactionDetailsScreen(transaction: transaction),
        ),
      ),
    );

    if ((result == true || result == null) && mounted) {
      _loadData();
    }
  }
}
