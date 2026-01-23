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
import '../account/account_details_screen.dart';
import '../account/accounts_list_screen.dart'; // Added import
import '../category/categories_list_screen.dart';
import '../transaction/transactions_list_screen.dart';
import '../transaction/create_transaction_screen.dart';
import '../transaction/transaction_details_screen.dart';
import '../settings/settings_screen.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/budget/budget_event.dart'; // Added
import '../../bloc/budget/budget_state.dart'; // Added
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_event.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/entities/account_entity.dart';
import '../../../domain/entities/budget_entity.dart'; // Added // Added
import '../budget/budgets_list_screen.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_bloc.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_event.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_state.dart';
import 'package:personal_finance/features/monitoring/presentation/widgets/trial_banner.dart';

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
        BlocProvider(
          create: (_) => sl<LicenseBloc>()..add(CheckLicenseStatus()),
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
      // Cargar categorías (para lookups en details)
      context.read<CategoryBloc>().add(GetUserCategoriesEvent(userId: userId));

      // Balance Total se calculará de las cuentas cargadas

      // Cargar transacciones del mes actual
      final now = DateTime.now();
      context.read<TransactionBloc>().add(
            GetMonthlyTransactionsEvent(
              userId: userId,
              year: now.year,
              month: now.month,
              targetCurrency: userState.user.currency,
            ),
          );

      // Cargar presupuestos para notificaciones
      context.read<BudgetBloc>().add(
            GetMonthlyBudgetsEvent(
              userId: userId,
              year: now.year,
              month: now.month,
            ),
          );
    }
  }

  void _refreshData() {
    _loadData();
    context.read<LicenseBloc>().add(CheckLicenseStatus());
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
            // Notifications Bell
            BlocBuilder<BudgetBloc, BudgetState>(
              builder: (context, state) {
                int alertCount = 0;
                if (state is BudgetLoaded) {
                  alertCount = state.budgets
                      .where((b) => b.status != BudgetStatus.good)
                      .length;
                }

                return IconButton(
                  icon: Badge(
                    label: Text(alertCount.toString()),
                    isLabelVisible: alertCount > 0,
                    child: const Icon(Icons.notifications),
                  ),
                  onPressed: () {
                    _showNotifications(context);
                  },
                  tooltip: 'Notificaciones',
                );
              },
            ),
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
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: userBloc,
                          child: const SettingsScreen(),
                        ),
                      ),
                    )
                    .then((_) => _refreshData());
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
                // Trial Banner
                BlocBuilder<LicenseBloc, LicenseState>(
                  builder: (context, state) {
                    if (state is LicenseLoaded && !state.status.isPro) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: 16.0),
                        child: TrialBanner(),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // Balance Total
                BlocBuilder<AccountBloc, AccountState>(
                  builder: (context, state) {
                    double totalBalance = 0;
                    if (state is AccountsLoaded) {
                      totalBalance = state.totalBalance;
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
                        // Navigate to AccountsListScreen
                        final userBloc = context.read<UserBloc>();
                        final accountBloc = context.read<AccountBloc>();

                        Navigator.of(context)
                            .push(
                              MaterialPageRoute(
                                builder: (_) => MultiBlocProvider(
                                  providers: [
                                    BlocProvider.value(value: userBloc),
                                    BlocProvider.value(value: accountBloc),
                                  ],
                                  child: const AccountsListScreen(),
                                ),
                              ),
                            )
                            .then((_) => _refreshData()); // Refresh on return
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
                                  onPressed: () =>
                                      _navigateToCreateAccount(context),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Crear Cuenta'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return BlocBuilder<UserBloc, UserState>(
                        builder: (context, userState) {
                          final homeCurrency = userState is UserLoaded
                              ? userState.user.currency
                              : null;

                          return SizedBox(
                            height: 170,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: state.accounts.length,
                              itemBuilder: (context, index) {
                                final account = state.accounts[index];
                                return GestureDetector(
                                  onTap: () => _navigateToAccountDetails(
                                      context, account),
                                  child: AccountCard(
                                    account: account,
                                    homeCurrency: homeCurrency,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    } // End if (state is AccountsLoaded)

                    if (state is AccountLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return const SizedBox.shrink();
                  }, // End builder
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
                        final accountBloc = context.read<AccountBloc>();
                        final categoryBloc = context.read<CategoryBloc>();

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider.value(value: userBloc),
                                BlocProvider.value(value: transactionBloc),
                                BlocProvider.value(value: accountBloc),
                                BlocProvider.value(value: categoryBloc),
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
                              onStatusToggle: (isPending) {
                                context.read<TransactionBloc>().add(
                                      UpdateTransactionEvent(
                                        transaction.copyWith(
                                            isPending: isPending),
                                        targetCurrency: currency,
                                      ),
                                    );
                              },
                            );
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 80), // Padding for FAB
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
                  await _navigateToCreateAccount(context);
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

  Future<void> _navigateToCreateAccount(BuildContext context) async {
    final userBloc = context.read<UserBloc>();
    final accountBloc = context.read<AccountBloc>();
    final userState = userBloc.state;

    if (userState is UserLoaded) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: accountBloc,
            child: CreateAccountScreen(
              currency: userState.user.currency,
              userId: userState.user.id!,
            ),
          ),
        ),
      );

      if (result == true && mounted) {
        // Refresh handled by CreateAccountScreen dispatching event?
        // CreateAccountScreen dispatches CreateAccountEvent.
        // AccountBloc handles it and emits AccountCreated.
        // It then usually should emit AccountsLoaded?
        // Checking AccountBloc logic: _onUpdateAccount -> emits AccountUpdated -> emits GetUserAccountsEvent.
        // _onCreateAccount (from before) -> emits AccountCreated -> Triggers reloading?
        // Let's check AccountBloc logic again later if needed.
        // Assuming it works like Update.
        // But refreshing Home Data (Transactions etc) might be needed?
        // Yes home might need refresh.
        _refreshData();
      }
    }
  }

  Future<void> _navigateToAccountDetails(
      BuildContext context, AccountEntity account) async {
    final accountBloc = context.read<AccountBloc>();
    final userBloc = context.read<UserBloc>();

    // We pass UserBloc as well if needed, but AccountDetails mainly needs AccountBloc.
    // However, if we edit, we might need other things?
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: accountBloc),
            BlocProvider.value(value: userBloc),
          ],
          child: AccountDetailsScreen(account: account),
        ),
      ),
    );

    if (mounted) {
      _refreshData();
    }
  }

  Future<void> _navigateToDetails(
      BuildContext context, TransactionEntity transaction) async {
    final userBloc = context.read<UserBloc>();
    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final accountBloc = context.read<AccountBloc>();

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: userBloc),
            BlocProvider.value(value: transactionBloc),
            BlocProvider.value(value: categoryBloc),
            BlocProvider.value(value: accountBloc),
          ],
          child: TransactionDetailsScreen(transaction: transaction),
        ),
      ),
    );

    if ((result == true || result == null) && mounted) {
      _loadData();
    }
  }

  void _showNotifications(BuildContext context) {
    final state = context.read<BudgetBloc>().state;
    if (state is! BudgetLoaded) return;

    final alerts =
        state.budgets.where((b) => b.status != BudgetStatus.good).toList();

    if (alerts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No tienes notificaciones pendientes')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notificaciones de Presupuesto'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: alerts.length,
            itemBuilder: (ctx, index) {
              final budget = alerts[index];
              final isExceeded = budget.status == BudgetStatus.exceeded;
              return ListTile(
                leading: Icon(
                  isExceeded ? Icons.error : Icons.warning,
                  color: isExceeded ? Colors.red : Colors.orange,
                ),
                title: Text(budget.category?.name ?? 'Categoría'),
                subtitle: Text(
                  isExceeded
                      ? 'Excedido: ${(budget.usagePercentage * 100).toStringAsFixed(1)}%'
                      : 'Alerta: ${(budget.usagePercentage * 100).toStringAsFixed(1)}%',
                ),
                trailing: Text(
                  isExceeded ? 'Excedido' : 'Cuidado',
                  style: TextStyle(
                    color: isExceeded ? Colors.red : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
