import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/user_profile.dart';
import '../../bloc/dashboard/dashboard_bloc.dart';
import '../../bloc/dashboard/dashboard_event.dart';
import '../../bloc/dashboard/dashboard_state.dart';
import '../../../domain/entities/financial_entities.dart';
import '../categories/category_management_view.dart';
import '../transactions/add_transaction_view.dart';
import '../transactions/transaction_detail_sheet.dart';
import '../../core/utils/category_icon_mapper.dart';
import '../accounts/add_account_view.dart';
import '../../bloc/category/category_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/transactions/transaction_bloc.dart';
import '../../bloc/transactions/transaction_event.dart';
import '../../bloc/notification/notification_bloc.dart';
import '../../bloc/notification/notification_event.dart';
import '../../bloc/notification/notification_state.dart';
import '../../widgets/notification_banner.dart';
import '../../widgets/budget/emergency_fund_card.dart';
import '../notifications/notification_history_view.dart';
import 'net_worth_hub_screen.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    context.read<DashboardBloc>().add(LoadDashboardData());
    context.read<CategoryBloc>().add(
      const LoadCategories(CategoryType.expense),
    );
    context.read<CategoryBloc>().add(const LoadCategories(CategoryType.income));
  }

  void _loadNotifications(String userId) {
    context.read<NotificationBloc>().add(LoadNotifications(userId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardBloc, DashboardState>(
      listener: (context, state) {
        // Cargar notificaciones cuando el dashboard esté listo
        if (state is DashboardLoaded) {
          _loadNotifications(state.user.id);
        }
      },
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is DashboardLoaded) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _navigateToAddTransaction(context),
              backgroundColor: const Color(0xFF6366F1),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Transacción',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: RefreshIndicator(
              color: Colors.greenAccent,
              backgroundColor: const Color(0xFF1E1E1E),
              onRefresh: () async {
                _refreshData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOLA, ${state.user.name.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tu Resumen Financiero',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        _buildNotificationIcon(context, state.user.id),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Banner de notificaciones
                    // Banner de notificaciones
                    NotificationBanner(userId: state.user.id),
                    _buildBalanceRibbon(context, state),
                    if (state.emergencyFundStatus != null) ...[
                      const SizedBox(height: 24),
                      EmergencyFundCard(status: state.emergencyFundStatus!),
                    ],
                    const SizedBox(height: 48),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mis Cuentas',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('Ver todas'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildAccountsList(context, state),
                    const SizedBox(height: 48),
                    _buildPatrimonioSummary(context, state),
                    const SizedBox(height: 48),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Movimientos Recientes',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CategoryManagementView(),
                            ),
                          ),
                          icon: const Icon(Icons.category_outlined, size: 16),
                          label: const Text('Categorías'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildRecentTransactions(context, state),
                  ],
                ),
              ),
            ),
          );
        } else if (state is DashboardError) {
          return Center(child: Text(state.message));
        }
        return const Center(child: Text('Iniciando...'));
      },
    );
  }

  Widget _buildRecentTransactions(
    BuildContext context,
    DashboardLoaded dashboardState,
  ) {
    final transactions = dashboardState.recentTransactions;

    if (transactions.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Colors.white.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 8),
            Text(
              'Sin movimientos recientes',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            ),
          ],
        ),
      );
    }

    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, categoryState) {
        final List<Category> categories = categoryState is CategoryLoaded
            ? categoryState.categories
            : [];

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: transactions.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final tx = transactions[index];
            final category = _findCategory(tx.categoryId, categories);
            return _buildTransactionItem(
              context,
              tx,
              category,
              dashboardState.summary.accounts,
              categories,
            );
          },
        );
      },
    );
  }

  Category? _findCategory(String? categoryId, List<Category> categories) {
    if (categoryId == null) return null;
    for (var cat in categories) {
      if (cat.id == categoryId) return cat;
      for (var sub in cat.subCategories) {
        if (sub.id == categoryId) return sub;
      }
    }
    return null;
  }

  Category? _findParentCategory(
    Category subCategory,
    List<Category> categories,
  ) {
    if (subCategory.parentId == null) return null;
    for (var cat in categories) {
      if (cat.id == subCategory.parentId) return cat;
    }
    return null;
  }

  Widget _buildTransactionItem(
    BuildContext context,
    Transaction tx,
    Category? category,
    List<Account> accounts,
    List<Category> allCategories,
  ) {
    final isIncome = tx.type == TransactionType.income;
    final isTransfer = tx.type == TransactionType.transfer;

    final copFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: r'$',
      decimalDigits: 0,
    );

    final color = isIncome
        ? Colors.greenAccent
        : isTransfer
        ? Colors.blueAccent
        : Colors.redAccent;

    // Resolve icon
    IconData iconData = isTransfer
        ? Icons.swap_horiz_rounded
        : Icons.receipt_long_outlined;
    if (category != null) {
      iconData = CategoryIconMapper.getIcon(category.iconCode);
    } else if (isIncome) {
      iconData = Icons.add_chart_rounded;
    }

    return InkWell(
      onTap: () => _showTransactionDetail(
        context,
        tx,
        category,
        accounts,
        allCategories,
      ),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF191919),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.note?.isNotEmpty == true
                        ? tx.note!
                        : (category?.name ?? 'Transacción'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    DateFormat('dd MMM, yyyy').format(tx.date),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${isIncome ? '+' : '-'}${copFormat.format(tx.amount)}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTransactionDetail(
    BuildContext context,
    Transaction tx,
    Category? category,
    List<Account> accounts,
    List<Category> allCategories,
  ) {
    final account = accounts.firstWhere((a) => a.id == tx.accountId);
    final toAccount = tx.toAccountId != null
        ? accounts.firstWhere((a) => a.id == tx.toAccountId)
        : null;

    final parentCategory = category != null
        ? _findParentCategory(category, allCategories)
        : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TransactionDetailSheet(
        transaction: tx,
        category: category,
        parentCategory: parentCategory,
        account: account,
        toAccount: toAccount,
        onDelete: () {
          context.read<TransactionBloc>().add(
            DeleteTransaction(
              transaction: tx,
              currentAccountBalance: account.balance,
              destinationAccountBalance: toAccount?.balance,
            ),
          );
          // Auto-refresh after a small delay to ensure DB update
          Future.delayed(const Duration(milliseconds: 300), () {
            if (context.mounted) _refreshData();
          });
        },
      ),
    );
  }

  Widget _buildBalanceRibbon(BuildContext context, DashboardLoaded state) {
    final summary = state.summary;
    final isPrivate = state.user.privacyLevel == PrivacyLevel.private;

    // Nota: El usuario pidió formato tipo COP (puntos miles, coma decimal).
    // locale 'es_CO' usa puntos para miles y coma para decimales.
    final copFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 2,
    );

    String formatAmount(double amount) {
      if (isPrivate) return '•••• COP';
      return '${copFormat.format(amount)} COP';
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isVertical = constraints.maxWidth < 600;
        return Stack(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: isVertical
                    ? Column(
                        children: [
                          _buildBalanceItem(
                            context,
                            'SALDO DISPONIBLE',
                            formatAmount(summary.availableBalance),
                            Icons.account_balance_wallet_outlined,
                          ),
                          const SizedBox(height: 24),
                          Divider(color: Colors.white.withValues(alpha: 0.1)),
                          const SizedBox(height: 24),
                          _buildBalanceItem(
                            context,
                            'PATRIMONIO TOTAL',
                            formatAmount(summary.netWorth),
                            Icons.auto_graph_rounded,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NetWorthHubScreen(),
                                ),
                              ),
                              child: _buildBalanceItem(
                                context,
                                'SALDO DISPONIBLE',
                                formatAmount(summary.availableBalance),
                                Icons.account_balance_wallet_outlined,
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 60,
                            color: Colors.white.withValues(alpha: 0.1),
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          Expanded(
                            flex: 4,
                            child: InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NetWorthHubScreen(),
                                ),
                              ),
                              child: _buildBalanceItem(
                                context,
                                'PATRIMONIO TOTAL',
                                formatAmount(summary.netWorth),
                                Icons.auto_graph_rounded,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            // Privacy Toggle
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                onPressed: () {
                  context.read<DashboardBloc>().add(TogglePrivacyMode());
                },
                icon: Icon(
                  isPrivate
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.white.withValues(alpha: 0.3),
                  size: 18,
                ),
                tooltip: isPrivate ? 'Mostrar Saldos' : 'Ocultar Saldos',
              ),
            ),
            // Botón Hub de Patrimonio (reemplaza Add Asset directo)
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NetWorthHubScreen()),
                ),
                icon: const Icon(
                  Icons.account_balance_outlined,
                  color: Colors.blueAccent,
                ),
                tooltip: 'Mi Patrimonio',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBalanceItem(
    BuildContext context,
    String label,
    String amount,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.5)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountsList(BuildContext context, DashboardLoaded state) {
    final summary = state.summary;
    final isPrivate = state.user.privacyLevel == PrivacyLevel.private;

    if (summary.accounts.isEmpty) {
      return _buildEmptyAccountsState(context);
    }
    return SizedBox(
      height: 200,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          // Placeholder for "Add Account"
          _buildAddAccountCard(context),
          const SizedBox(width: 16),
          ...summary.accounts.map((account) {
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _buildAccountCard(context, account, isPrivate),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyAccountsState(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddAccountView()),
        );
        if (result == true && context.mounted) {
          context.read<DashboardBloc>().add(LoadDashboardData());
        }
      },
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 48,
              color: Colors.greenAccent.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No tienes cuentas registradas',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Toca aquí para agregar tu primera cuenta',
              style: TextStyle(fontSize: 14, color: Colors.greenAccent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(
    BuildContext context,
    Account account,
    bool isPrivate,
  ) {
    final copFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 2,
    );

    final amountText = isPrivate ? '••••' : copFormat.format(account.balance);

    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getAccountIcon(account.type),
                  color: Colors.greenAccent,
                  size: 20,
                ),
              ),
              Text(
                _getAccountTypeLabel(account),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                amountText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddAccountCard(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddAccountView()),
        );
        if (result == true && context.mounted) {
          context.read<DashboardBloc>().add(LoadDashboardData());
        }
      },
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.greenAccent.withValues(alpha: 0.3),
            style: BorderStyle.none,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.greenAccent, size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Agregar Cuenta',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.greenAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatrimonioSummary(BuildContext context, DashboardLoaded state) {
    final summary = state.summary;
    final isPrivate = state.user.privacyLevel == PrivacyLevel.private;
    final copFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    String format(double val) => isPrivate ? '••••' : copFormat.format(val);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detalle de Patrimonio',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                title: 'Activos',
                amount: format(summary.totalAssets),
                icon: Icons.diamond_outlined,
                color: Colors.amber,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryCard(
                title: 'Deudas',
                amount: format(summary.totalLiabilities),
                icon: Icons.money_off_csred_outlined,
                color: Colors.redAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              color: title == 'Deudas' ? Colors.redAccent : Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getAccountIcon(AccountType type) {
    switch (type) {
      case AccountType.bank:
        return Icons.account_balance_outlined;
      case AccountType.wallet:
        return Icons.account_balance_wallet_outlined;
      case AccountType.crypto:
        return Icons.currency_bitcoin_rounded;
      case AccountType.investment:
        return Icons.trending_up_rounded;
      case AccountType.cash:
        return Icons.payments_outlined;
      case AccountType.creditCard:
        return Icons.credit_card_rounded;
    }
  }

  String _getAccountTypeLabel(Account account) {
    String typeLabel;
    switch (account.type) {
      case AccountType.bank:
        typeLabel = account.subtype == 'checking' ? 'CORRIENTE' : 'AHORROS';
        break;
      case AccountType.wallet:
        typeLabel = 'BILLETERA';
        break;
      case AccountType.crypto:
        typeLabel = 'CRIPTO';
        break;
      case AccountType.investment:
        typeLabel = 'INVERSIÓN';
        break;
      case AccountType.cash:
        typeLabel = 'EFECTIVO';
        break;
      case AccountType.creditCard:
        typeLabel = account.subtype == 'debit' ? 'T. DÉBITO' : 'T. CRÉDITO';
        break;
    }
    return typeLabel;
  }

  void _navigateToAddTransaction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionView()),
    );
  }

  Widget _buildNotificationIcon(BuildContext context, String userId) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        int unreadCount = 0;
        bool hasCritical = false;

        if (state is NotificationsLoaded) {
          unreadCount = state.unreadCount;
          hasCritical = state.hasCriticalNotifications;
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<NotificationBloc>(),
                  child: NotificationHistoryView(userId: userId),
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasCritical
                    ? Colors.redAccent.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.05),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  unreadCount > 0
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_outlined,
                  color: hasCritical
                      ? Colors.redAccent
                      : unreadCount > 0
                      ? Colors.orangeAccent
                      : Colors.white.withValues(alpha: 0.5),
                  size: 22,
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: hasCritical
                            ? Colors.redAccent
                            : Colors.orangeAccent,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        unreadCount > 9 ? '9+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
