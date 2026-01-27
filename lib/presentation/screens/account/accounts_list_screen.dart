import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/account_entity.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_event.dart'; // Added
import '../../bloc/account/account_state.dart';
import '../../bloc/user/user_bloc.dart';
import '../../bloc/user/user_state.dart';
import '../../widgets/account_card.dart';
import 'account_details_screen.dart';
import 'create_account_screen.dart';

class AccountsListScreen extends StatelessWidget {
  const AccountsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Cuentas'),
      ),
      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, userState) {
          final homeCurrency =
              userState is UserLoaded ? userState.user.currency : null;

          return BlocBuilder<AccountBloc, AccountState>(
            builder: (context, state) {
              if (state is AccountLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is AccountsLoaded) {
                if (state.accounts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No tienes cuentas activas'),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => _navigateToCreateAccount(context),
                          child: const Text('Crear primera cuenta'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.accounts.length,
                  separatorBuilder: (ctx, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final account = state.accounts[index];
                    return GestureDetector(
                      onTap: () => _navigateToDetails(context, account),
                      child: AccountCard(
                        account: account,
                        homeCurrency: homeCurrency,
                      ),
                    );
                  },
                );
              } else if (state is AccountError) {
                return Center(child: Text('Error: ${state.message}'));
              }
              return const SizedBox.shrink();
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToCreateAccount(context),
        tooltip: 'Crear nueva cuenta',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _navigateToCreateAccount(BuildContext context) async {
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
              isEditMode: false,
            ),
          ),
        ),
      );

      // No need to manually refresh here if we listen to AccountBloc updates,
      // but CreateAccountScreen usually triggers an event that updates the state.
      // AccountBloc's CreateAccountEvent handler emits `AccountCreated` then assumes
      // caller refreshes or it reloads?
      // Actually `CreateAccountScreen` pops with `true`.
      // `HomeScreen` refreshes on `true`.
      // We assume `AccountBloc` might NOT auto-reload list after create unless explicitly told.
      // Let's check `CreateAccountScreen` logic again. It emits `CreateAccountEvent`.
      // `AccountBloc` handles it.
      // Ideally `AccountsListScreen` should be reactive.
      // If we need to trigger refresh:
      if (result == true) {
        // Assuming AccountBloc has an event to reload accounts.
        // But we need userId.
        accountBloc.add(GetUserAccountsEvent(userId: userState.user.id!));
      }
    }
  }

  void _navigateToDetails(BuildContext context, AccountEntity account) async {
    final accountBloc = context.read<AccountBloc>();
    final userBloc = context.read<UserBloc>();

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

    // Refresh list on return in case of edits/deletes
    if (userBloc.state is UserLoaded) {
      final userId = (userBloc.state as UserLoaded).user.id!;
      accountBloc.add(GetUserAccountsEvent(userId: userId));
    }
  }
}
