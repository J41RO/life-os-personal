import 'package:equatable/equatable.dart';
import '../../../domain/entities/account_entity.dart';

/// Base class for Account state
abstract class AccountState extends Equatable {
  /// Constructor
  const AccountState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class AccountInitial extends AccountState {
  /// Constructor
  const AccountInitial();
}

/// Loading state
class AccountLoading extends AccountState {
  /// Constructor
  const AccountLoading();
}

/// State when accounts are loaded
class AccountsLoaded extends AccountState {
  /// List of accounts
  final List<AccountEntity> accounts;

  /// The calculated total balance in home currency
  final double totalBalance;

  /// Constructor
  const AccountsLoaded(this.accounts, {this.totalBalance = 0.0});

  @override
  List<Object?> get props => [accounts, totalBalance];
}

/// State when account is created
class AccountCreated extends AccountState {
  /// Created account
  final AccountEntity account;

  /// Constructor
  const AccountCreated(this.account);

  @override
  List<Object?> get props => [account];
}

/// State when account balance is updated
class AccountBalanceUpdated extends AccountState {
  /// Updated account
  final AccountEntity account;

  /// Constructor
  const AccountBalanceUpdated(this.account);

  @override
  List<Object?> get props => [account];
}

/// State when total balance is loaded
class TotalBalanceLoaded extends AccountState {
  /// Total balance
  final double totalBalance;

  /// Constructor
  const TotalBalanceLoaded(this.totalBalance);

  @override
  List<Object?> get props => [totalBalance];
}

/// State when account is deactivated
class AccountDeactivated extends AccountState {
  /// Deactivated account
  final AccountEntity account;

  /// Constructor
  const AccountDeactivated(this.account);

  @override
  List<Object?> get props => [account];
}

/// Error state
class AccountError extends AccountState {
  /// Error message
  final String message;

  /// Constructor
  const AccountError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when account is updated
class AccountUpdated extends AccountState {
  /// The updated account
  final AccountEntity account;

  /// Constructor
  const AccountUpdated(this.account);

  @override
  List<Object?> get props => [account];
}

/// State when account is deleted
class AccountDeleted extends AccountState {
  /// Constructor
  const AccountDeleted();
}
