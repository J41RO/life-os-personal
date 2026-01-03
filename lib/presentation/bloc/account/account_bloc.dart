import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/account/create_account_usecase.dart';
import '../../../domain/usecases/account/get_user_accounts_usecase.dart';
import '../../../domain/usecases/account/update_account_balance_usecase.dart';
import '../../../domain/usecases/account/get_total_balance_usecase.dart';
import '../../../domain/usecases/account/deactivate_account_usecase.dart';
import 'account_event.dart';
import 'account_state.dart';

/// Bloc for managing account state
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  /// Create account use case
  final CreateAccountUseCase createAccount;

  /// Get user accounts use case
  final GetUserAccountsUseCase getUserAccounts;

  /// Update account balance use case
  final UpdateAccountBalanceUseCase updateAccountBalance;

  /// Get total balance use case
  final GetTotalBalanceUseCase getTotalBalance;

  /// Deactivate account use case
  final DeactivateAccountUseCase deactivateAccount;

  /// Constructor
  AccountBloc({
    required this.createAccount,
    required this.getUserAccounts,
    required this.updateAccountBalance,
    required this.getTotalBalance,
    required this.deactivateAccount,
  }) : super(const AccountInitial()) {
    on<GetUserAccountsEvent>(_onGetUserAccounts);
    on<CreateAccountEvent>(_onCreateAccount);
    on<UpdateAccountBalanceEvent>(_onUpdateAccountBalance);
    on<GetTotalBalanceEvent>(_onGetTotalBalance);
    on<DeactivateAccountEvent>(_onDeactivateAccount);
  }

  Future<void> _onGetUserAccounts(
    GetUserAccountsEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(const AccountLoading());

    final result = await getUserAccounts(
      userId: event.userId,
      activeOnly: event.activeOnly,
    );

    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (accounts) => emit(AccountsLoaded(accounts)),
    );
  }

  Future<void> _onCreateAccount(
    CreateAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(const AccountLoading());

    final result = await createAccount(
      userId: event.userId,
      name: event.name,
      type: event.type,
      initialBalance: event.initialBalance,
      currency: event.currency,
      icon: event.icon,
      color: event.color,
    );

    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (account) {
        emit(AccountCreated(account));
        add(GetUserAccountsEvent(userId: event.userId));
      },
    );
  }

  Future<void> _onUpdateAccountBalance(
    UpdateAccountBalanceEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(const AccountLoading());

    final result = await updateAccountBalance(
      accountId: event.accountId,
      newBalance: event.newBalance,
    );

    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (account) => emit(AccountBalanceUpdated(account)),
    );
  }

  Future<void> _onGetTotalBalance(
    GetTotalBalanceEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(const AccountLoading());

    final result = await getTotalBalance(
      userId: event.userId,
      includeInactive: event.includeInactive,
    );

    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (totalBalance) => emit(TotalBalanceLoaded(totalBalance)),
    );
  }

  Future<void> _onDeactivateAccount(
    DeactivateAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(const AccountLoading());

    final result = await deactivateAccount(accountId: event.accountId);

    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (account) => emit(AccountDeactivated(account)),
    );
  }
}
