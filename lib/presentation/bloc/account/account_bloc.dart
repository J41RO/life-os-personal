import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/account/create_account_usecase.dart';
import '../../../domain/usecases/account/get_user_accounts_usecase.dart';
import '../../../domain/usecases/account/update_account_balance_usecase.dart';
import '../../../domain/usecases/account/get_total_balance_usecase.dart';
import '../../../domain/usecases/account/deactivate_account_usecase.dart';
import '../../../domain/usecases/account/update_account_usecase.dart';
import '../../../domain/usecases/account/delete_account_usecase.dart';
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

  /// Update account use case
  final UpdateAccountUseCase updateAccount;

  /// Delete account use case
  final DeleteAccountUseCase deleteAccount;

  /// Constructor
  AccountBloc({
    required this.createAccount,
    required this.getUserAccounts,
    required this.updateAccountBalance,
    required this.getTotalBalance,
    required this.deactivateAccount,
    required this.updateAccount,
    required this.deleteAccount,
  }) : super(const AccountInitial()) {
    on<GetUserAccountsEvent>(_onGetUserAccounts);
    on<CreateAccountEvent>(_onCreateAccount);
    on<UpdateAccountBalanceEvent>(_onUpdateAccountBalance);
    on<GetTotalBalanceEvent>(_onGetTotalBalance);
    on<DeactivateAccountEvent>(_onDeactivateAccount);
    on<UpdateAccountEvent>(_onUpdateAccount);
    on<DeleteAccountEvent>(_onDeleteAccount);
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

    if (result.isLeft()) {
      final failure = result.fold((f) => f, (_) => throw StateError('unreachable'));
      emit(AccountError(failure.message));
      return;
    }

    final accounts = result.fold((_) => throw StateError('unreachable'), (a) => a);

    // Calculate accurate multi-currency total
    final totalResult = await getTotalBalance(
      userId: event.userId,
      includeInactive: !event.activeOnly,
    );

    if (totalResult.isLeft()) {
      // Safe fallback: emit loaded with 0 total
      emit(AccountsLoaded(accounts, totalBalance: 0.0));
      return;
    }

    final calculatedTotal = totalResult.fold((_) => 0.0, (t) => t);
    emit(AccountsLoaded(accounts, totalBalance: calculatedTotal));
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

  Future<void> _onUpdateAccount(
    UpdateAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(const AccountLoading());

    final result = await updateAccount(event.account);

    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (account) {
        emit(AccountUpdated(account));
        add(GetUserAccountsEvent(userId: event.userId));
      },
    );
  }

  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(const AccountLoading());

    final result = await deleteAccount(event.accountId);

    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (_) {
        emit(const AccountDeleted());
        add(GetUserAccountsEvent(userId: event.userId));
      },
    );
  }
}
