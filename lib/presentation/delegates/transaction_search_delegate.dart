import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/transaction/transaction_bloc.dart';
import '../bloc/transaction/transaction_event.dart';
import '../bloc/transaction/transaction_state.dart';
import '../bloc/user/user_bloc.dart';
import '../bloc/user/user_state.dart';
import '../widgets/transaction_list_item.dart';

class TransactionSearchDelegate extends SearchDelegate {
  final TransactionBloc transactionBloc;
  final UserBloc userBloc;

  TransactionSearchDelegate({
    required this.transactionBloc,
    required this.userBloc,
  });

  @override
  String get searchFieldLabel => 'Buscar transacciones...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
        // Refresh original list when closing search
        final userState = userBloc.state;
        if (userState is UserLoaded) {
          final now = DateTime.now();
          transactionBloc.add(GetMonthlyTransactionsEvent(
            userId: userState.user.id!,
            year: now.year,
            month: now.month,
            targetCurrency: userState.user.currency,
          ));
        }
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text('Ingresa un término de búsqueda'));
    }

    final userState = userBloc.state;
    if (userState is! UserLoaded) {
      return const Center(child: Text('Usuario no cargado'));
    }

    transactionBloc.add(SearchTransactionsEvent(
      userId: userState.user.id!,
      query: query,
    ));

    return BlocBuilder<TransactionBloc, TransactionState>(
      bloc: transactionBloc,
      builder: (context, state) {
        if (state.status == TransactionStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == TransactionStatus.failure) {
          return Center(child: Text('Error: ${state.errorMessage}'));
        }

        if (state.transactions.isEmpty) {
          return const Center(child: Text('No se encontraron resultados'));
        }

        return ListView.builder(
          itemCount: state.transactions.length,
          itemBuilder: (context, index) {
            final transaction = state.transactions[index];
            return TransactionListItem(
              transaction: transaction,
              currency: userState
                  .user.currency, // Use user currency for search results
              onTap: () {
                // Navigate to details if needed, or just show info
                // For now, maybe nice to just show it
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('Busca por descripción o notas'),
          ],
        ),
      );
    }
    // Optional: Auto-search as you type?
    // Let's rely on explicit search (Enter) for now, or just mirror buildResults
    return buildResults(context);
  }
}
