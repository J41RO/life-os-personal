import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/debts/debts_bloc.dart';
import '../../bloc/debts/debts_event.dart';
import '../../bloc/debts/debts_state.dart';
import '../../bloc/account/account_bloc.dart'; // Added
import '../../bloc/transaction/transaction_bloc.dart'; // Added
import '../../bloc/category/category_bloc.dart'; // Added
import '../../widgets/debt_card.dart';
import 'add_debt_screen.dart';
import 'debt_detail_screen.dart'; // Added

class DebtsScreen extends StatelessWidget {
  final int userId;
  const DebtsScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Deudas y Préstamos'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Por Pagar (Debo)', icon: Icon(Icons.money_off)),
              Tab(
                  text: 'Por Cobrar (Me Deben)',
                  icon: Icon(Icons.attach_money)),
            ],
            indicatorColor: Colors.amber,
          ),
        ),
        body: BlocConsumer<DebtsBloc, DebtsState>(
          listener: (context, state) {
            if (state is DebtsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(state.message), backgroundColor: Colors.red),
              );
            }
          },
          builder: (context, state) {
            if (state is DebtsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is DebtsLoaded) {
              return TabBarView(
                children: [
                  _buildDebtList(context, state.liabilities,
                      'No tienes deudas pendientes 🎉'),
                  _buildDebtList(
                      context, state.assets, 'Nadie te debe dinero 🤷‍♂️'),
                ],
              );
            }
            return const Center(child: Text('Iniciando...'));
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final debtsBloc = context.read<DebtsBloc>();
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: debtsBloc,
                  child: AddDebtScreen(userId: userId),
                ),
              ),
            );
            if (result == true) {
              if (context.mounted) {
                debtsBloc.add(LoadDebtsEvent(userId));
              }
            }
          },
          label: const Text('Nueva Deuda'),
          icon: const Icon(Icons.add),
          backgroundColor: Colors.amber,
        ),
      ),
    );
  }

  Widget _buildDebtList(
      BuildContext context, List<dynamic> debts, String emptyMessage) {
    if (debts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline,
                size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(emptyMessage, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: debts.length,
      itemBuilder: (context, index) {
        final debt = debts[index];
        return DebtCard(
          debt: debt,
          onTap: () {
            // Navigate to detail screen
            final debtsBloc = context.read<DebtsBloc>();
            final accountBloc = context.read<AccountBloc>();
            final transactionBloc = context.read<TransactionBloc>();
            final categoryBloc = context.read<CategoryBloc>();

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(value: debtsBloc),
                    BlocProvider.value(value: accountBloc),
                    BlocProvider.value(value: transactionBloc),
                    BlocProvider.value(value: categoryBloc),
                  ],
                  child: DebtDetailScreen(debt: debt),
                ),
              ),
            ).then((_) {
              // Reload on return to ensure lists are updated if deletions occurred
              if (context.mounted) {
                context.read<DebtsBloc>().add(LoadDebtsEvent(userId));
              }
            });
          },
        );
      },
    );
  }
}
