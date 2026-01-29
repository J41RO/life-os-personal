import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
import '../../bloc/debts/debts_bloc.dart'; // Added
import '../../bloc/debts/debts_event.dart'; // Added
import '../../bloc/debts/debts_state.dart'; // Added
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_event.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/entities/account_entity.dart';
import '../../../domain/entities/budget_entity.dart'; // Added // Added
import '../budget/budgets_list_screen.dart';
import '../debts/debts_screen.dart'; // Added
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_bloc.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_event.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_state.dart';
import 'package:personal_finance/features/monitoring/presentation/widgets/trial_banner.dart';

import '../../bloc/recurring/recurring_bloc.dart';
import '../../bloc/recurring/recurring_event.dart';
import '../../bloc/backup/backup_bloc.dart';
import 'package:personal_finance/features/update/presentation/bloc/update_bloc.dart';
import 'package:personal_finance/features/update/presentation/bloc/update_state.dart';
import 'package:personal_finance/features/update/presentation/dialogs/update_download_dialog.dart';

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
          create: (_) => sl<DebtsBloc>(),
        ),
        BlocProvider(
          create: (_) => sl<RecurringBloc>(),
        ),
        BlocProvider(
          create: (_) => sl<LicenseBloc>()..add(CheckLicenseStatus()),
        ),
        BlocProvider(
          create: (_) => sl<BackupBloc>()..add(CheckBackupStatusEvent()),
        ),
        BlocProvider(
          create: (_) => sl<UpdateBloc>()..add(StartPollingEvent()),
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
    _autoConnectGoogleDrive();
  }

  /// Auto-connect Google Drive if enabled during onboarding
  Future<void> _autoConnectGoogleDrive() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final googleDriveEnabled = prefs.getBool('google_drive_enabled') ?? false;
      final alreadyConnected =
          prefs.getBool('google_drive_auto_connected') ?? false;

      // Only auto-connect once after onboarding
      if (googleDriveEnabled && !alreadyConnected && mounted) {
        debugPrint('🔄 Auto-connecting Google Drive after onboarding...');
        context.read<BackupBloc>().add(ConnectCloudEvent());

        // Mark as connected to avoid re-triggering
        await prefs.setBool('google_drive_auto_connected', true);
        debugPrint('✅ Google Drive auto-connect triggered');
      }
    } catch (e) {
      debugPrint('⚠️ Failed to auto-connect Google Drive: $e');
    }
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

      // Cargar deudas para notificaciones
      context.read<DebtsBloc>().add(LoadDebtsEvent(userId));

      // Check recurring transactions
      context.read<RecurringBloc>().add(CheckDueRecurringEvent(userId));
    }
  }

  void _refreshData() {
    _loadData();
    context.read<LicenseBloc>().add(CheckLicenseStatus());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateBloc, UpdateState>(
      listener: (context, state) {
        if (state.updateInfo != null &&
            !state.isChecking &&
            !state.isDownloading) {
          showUpdateDialog(context, state.updateInfo!);
        }
      },
      child: BlocListener<UserBloc, UserState>(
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
              // Founder Badge
              BlocBuilder<LicenseBloc, LicenseState>(
                builder: (context, state) {
                  if (state is LicenseLoaded &&
                      state.status.status == 'lifetime') {
                    return const Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: Tooltip(
                        message: 'Founder de Life OS',
                        child:
                            Icon(Icons.workspace_premium, color: Colors.amber),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              // Notifications Bell
              BlocBuilder<BudgetBloc, BudgetState>(
                builder: (context, budgetState) {
                  return BlocBuilder<DebtsBloc, DebtsState>(
                    builder: (context, debtState) {
                      int alertCount = 0;

                      // Count Budget Alerts
                      if (budgetState is BudgetLoaded) {
                        alertCount += budgetState.budgets.where((b) {
                          final key = "${b.id}_${b.year}_${b.month}";
                          final isSeen =
                              budgetState.seenNotificationKeys.contains(key);
                          return b.status != BudgetStatus.good && !isSeen;
                        }).length;
                      }

                      // Count Debt Alerts
                      if (debtState is DebtsLoaded) {
                        alertCount += debtState.liabilities.where((d) {
                          final key = d.id.toString();
                          final isSeen =
                              debtState.seenNotificationKeys.contains(key);
                          return !d.isPaid && d.daysRemaining <= 7 && !isSeen;
                        }).length;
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
                icon: const Icon(
                    Icons.handshake), // Icon representing deals/debts
                onPressed: () {
                  final userBloc = context.read<UserBloc>();
                  final debtsBloc =
                      context.read<DebtsBloc>(); // Capture existing bloc
                  final accountBloc =
                      context.read<AccountBloc>(); // Capture AccountBloc
                  final transactionBloc = context
                      .read<TransactionBloc>(); // Capture TransactionBloc
                  final categoryBloc =
                      context.read<CategoryBloc>(); // Capture CategoryBloc

                  final state = userBloc.state;
                  if (state is UserLoaded) {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (_) => MultiBlocProvider(
                              providers: [
                                BlocProvider.value(value: userBloc),
                                BlocProvider.value(value: debtsBloc),
                                BlocProvider.value(
                                    value: accountBloc), // Pass it
                                BlocProvider.value(
                                    value: transactionBloc), // Pass it
                                BlocProvider.value(
                                    value: categoryBloc), // Pass it
                              ],
                              child: DebtsScreen(userId: state.user.id!),
                            ),
                          ),
                        )
                        .then((_) => _refreshData());
                  }
                },
                tooltip: 'Deudas y Préstamos',
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  final userBloc = context.read<UserBloc>();
                  final backupBloc = context.read<BackupBloc>();
                  Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => MultiBlocProvider(
                            providers: [
                              BlocProvider.value(value: userBloc),
                              BlocProvider.value(value: backupBloc),
                              BlocProvider.value(
                                  value: context
                                      .read<UpdateBloc>()), // Pass UpdateBloc
                            ],
                            child: const SettingsScreen(),
                          ),
                        ),
                      )
                      .then((_) => _refreshData());
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Global Update Banner (Always on top of content)
              BlocBuilder<UpdateBloc, UpdateState>(
                builder: (context, state) {
                  if (state.updateInfo != null &&
                      state.updateInfo!.updateAvailable &&
                      !state.updateInfo!.isMandatory) {
                    return Material(
                      color: Colors.amber[700],
                      child: InkWell(
                        onTap: () =>
                            showUpdateDialog(context, state.updateInfo!),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.system_update,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Update disponible: ${state.updateInfo!.version}. Toca para instalar.',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios,
                                  size: 14, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              Expanded(
                child: RefreshIndicator(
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
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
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
                                            BlocProvider.value(
                                                value: accountBloc),
                                          ],
                                          child: const AccountsListScreen(),
                                        ),
                                      ),
                                    )
                                    .then((_) =>
                                        _refreshData()); // Refresh on return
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
                                          key: const Key(
                                              'home_empty_create_btn'),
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
                                          onTap: () =>
                                              _navigateToAccountDetails(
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
                              return const Center(
                                  child: CircularProgressIndicator());
                            }

                            return const SizedBox.shrink();
                          }, // End builder
                        ),
                        const SizedBox(height: 24),

                        // Resumen del mes
                        Text(
                          'Este Mes',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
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
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            TextButton(
                              onPressed: () {
                                // Capture existing Blocs to pass to the new route
                                final userBloc = context.read<UserBloc>();
                                final transactionBloc =
                                    context.read<TransactionBloc>();
                                final accountBloc = context.read<AccountBloc>();
                                final categoryBloc =
                                    context.read<CategoryBloc>();

                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => MultiBlocProvider(
                                      providers: [
                                        BlocProvider.value(value: userBloc),
                                        BlocProvider.value(
                                            value: transactionBloc),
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
                                    final homeCurrency = userState is UserLoaded
                                        ? userState.user.currency
                                        : 'COP';

                                    // Resolver moneda específica de la transacción basada en su cuenta
                                    String txCurrency = homeCurrency;
                                    final accountState =
                                        context.read<AccountBloc>().state;
                                    if (accountState is AccountsLoaded) {
                                      try {
                                        final account = accountState.accounts
                                            .firstWhere((a) =>
                                                a.id == transaction.accountId);
                                        txCurrency = account.currency;
                                      } catch (_) {}
                                    }

                                    return TransactionListItem(
                                      transaction: transaction,
                                      currency: txCurrency,
                                      homeCurrency: homeCurrency,
                                      onTap: () => _navigateToDetails(
                                          context, transaction),
                                      onStatusToggle: (isPending) {
                                        context.read<TransactionBloc>().add(
                                              UpdateTransactionEvent(
                                                transaction.copyWith(
                                                    isPending: isPending),
                                                targetCurrency: homeCurrency,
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
              ),
            ],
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
    // Capture the blocs from the parent context
    final budgetBloc = context.read<BudgetBloc>();
    final debtsBloc = context.read<DebtsBloc>();

    // Usar StatefulBuilder para refrescar el dialog localmente
    showDialog(
      context: context,
      builder: (ctx) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: budgetBloc),
          BlocProvider.value(value: debtsBloc),
          BlocProvider.value(value: context.read<RecurringBloc>()),
        ],
        child: StatefulBuilder(
          builder: (context, setStateDialog) {
            // Usamos context.watch para reconstruir el diálogo si el estado cambia
            final budgetState = context.watch<BudgetBloc>().state;
            final debtState = context.watch<DebtsBloc>().state;

            final List<Widget> alerts = [];

            // 1. Budget Alerts
            if (budgetState is BudgetLoaded) {
              final budgetAlerts = budgetState.budgets
                  .where((b) => b.status != BudgetStatus.good)
                  .toList();

              for (var budget in budgetAlerts) {
                final isExceeded = budget.status == BudgetStatus.exceeded;
                final key = "${budget.id}_${budget.year}_${budget.month}";
                final isSeen = budgetState.seenNotificationKeys.contains(key);

                alerts.add(ListTile(
                  leading: Icon(
                    isExceeded ? Icons.error : Icons.warning,
                    color: isExceeded ? Colors.red : Colors.orange,
                  ),
                  title: Text(
                    'Presupuesto: ${budget.category?.name ?? 'Categoría'}',
                    style: TextStyle(
                      decoration: isSeen ? TextDecoration.lineThrough : null,
                      color: isSeen ? Colors.grey : null,
                    ),
                  ),
                  subtitle: Text(
                    isExceeded
                        ? 'Excedido: ${(budget.usagePercentage * 100).toStringAsFixed(1)}%'
                        : 'Alerta: ${(budget.usagePercentage * 100).toStringAsFixed(1)}%',
                  ),
                  trailing: isSeen
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : IconButton(
                          icon: const Icon(Icons.mark_email_read),
                          tooltip: 'Marcar como revisado',
                          onPressed: () {
                            context.read<BudgetBloc>().add(
                                  MarkBudgetNotificationAsSeenEvent(budget.id!),
                                );
                          },
                        ),
                ));
              }
            }

            // 2. Debt Alerts
            if (debtState is DebtsLoaded) {
              // Filter liabilities that are NOT paid and are due soon (< 7 days) or overdue
              final debtAlerts = debtState.liabilities.where((d) {
                if (d.isPaid) return false;
                return d.daysRemaining <= 7;
              }).toList();

              for (var debt in debtAlerts) {
                final key = debt.id.toString();
                final isSeen = debtState.seenNotificationKeys.contains(key);
                final isOverdue = debt.daysRemaining < 0;

                alerts.add(ListTile(
                  leading: Icon(
                    Icons.money_off,
                    color: isOverdue ? Colors.red : Colors.orange,
                  ),
                  title: Text(
                      'Deuda por vencer: ${debt.description ?? (debt.type == 'payable' ? 'Debo' : 'Me deben')}'),
                  subtitle: Text(isOverdue
                      ? 'Venció hace ${debt.daysRemaining.abs()} días'
                      : 'Vence en ${debt.daysRemaining} días'),
                  trailing: isSeen
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : IconButton(
                          icon: const Icon(Icons.mark_email_read),
                          onPressed: () {
                            context
                                .read<DebtsBloc>()
                                .add(MarkDebtNotificationAsSeenEvent(debt.id!));
                          },
                        ),
                ));
              }
            }

            // 3. Recurring Transactions Alerts (Approval Required)
            // Use BlocProvider/Consumer logic from parent or watch here
            final recurringState = context.watch<RecurringBloc>().state;
            if (recurringState.dueTransactions.isNotEmpty) {
              for (var recurring in recurringState.dueTransactions) {
                alerts.add(ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.autorenew, color: Colors.white),
                  ),
                  title: Text(recurring.description ?? 'Pago Recurrente'),
                  subtitle: Text(
                      '\$${recurring.amount} • ${recurring.frequency.name}'),
                  enabled: true,
                ));

                // Add Action Buttons Row
                alerts.add(Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          context
                              .read<RecurringBloc>()
                              .add(SkipRecurringPaymentEvent(recurring));
                          // Close or refresh? Bloc listener handles refresh
                        },
                        child: const Text('Saltar',
                            style: TextStyle(color: Colors.grey)),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          context
                              .read<RecurringBloc>()
                              .add(ProcessRecurringPaymentEvent(recurring));
                        },
                        child: const Text('Registrar'),
                      ),
                    ],
                  ),
                ));
                alerts.add(const Divider());
              }
            }

            if (alerts.isEmpty) {
              return AlertDialog(
                title: const Text('Notificaciones'),
                content: const Text('No tienes notificaciones pendientes.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
                  ),
                ],
              );
            }

            return AlertDialog(
              title: const Text('Notificaciones'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: alerts,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
