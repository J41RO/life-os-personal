import 'package:equatable/equatable.dart';
import '../../../domain/entities/account_entity.dart';

/// Base class for Account events
abstract class AccountEvent extends Equatable {
  /// Constructor
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

/// Event to get user accounts
class GetUserAccountsEvent extends AccountEvent {
  /// User ID
  final int userId;

  /// Filter by active status
  final bool activeOnly;

  /// Constructor
  const GetUserAccountsEvent({
    required this.userId,
    this.activeOnly = true,
  });

  @override
  List<Object?> get props => [userId, activeOnly];
}

/// Event to create a new account
class CreateAccountEvent extends AccountEvent {
  /// User ID
  final int userId;

  /// Account name
  final String name;

  /// Account type
  final String type;

  /// Initial balance
  final double initialBalance;

  /// Currency
  final String currency;

  /// Icon
  final String? icon;

  /// Color
  final String? color;

  /// Constructor
  const CreateAccountEvent({
    required this.userId,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.currency,
    this.icon,
    this.color,
  });

  @override
  List<Object?> get props => [
        userId,
        name,
        type,
        initialBalance,
        currency,
        icon,
        color,
      ];
}

/// Event to update account balance
class UpdateAccountBalanceEvent extends AccountEvent {
  /// Account ID
  final int accountId;

  /// New balance
  final double newBalance;

  /// Constructor
  const UpdateAccountBalanceEvent({
    required this.accountId,
    required this.newBalance,
  });

  @override
  List<Object?> get props => [accountId, newBalance];
}

/// Event to get total balance
class GetTotalBalanceEvent extends AccountEvent {
  /// User ID
  final int userId;

  /// Include inactive accounts
  final bool includeInactive;

  /// Constructor
  const GetTotalBalanceEvent({
    required this.userId,
    this.includeInactive = false,
  });

  @override
  List<Object?> get props => [userId, includeInactive];
}

/// Event to deactivate account
class DeactivateAccountEvent extends AccountEvent {
  /// Account ID
  final int accountId;

  /// Constructor
  const DeactivateAccountEvent(this.accountId);

  @override
  List<Object?> get props => [accountId];
}

/// Event to update an account
class UpdateAccountEvent extends AccountEvent {
  /// The account to update
  final AccountEntity account;

  /// User ID for reloading
  final int userId;

  /// Constructor
  const UpdateAccountEvent({
    required this.account,
    required this.userId,
  });

  @override
  List<Object?> get props => [account, userId];
}

/// Event to delete an account
class DeleteAccountEvent extends AccountEvent {
  /// The ID of the account to delete
  final int accountId;

  /// User ID for reloading
  final int userId;

  /// Constructor
  const DeleteAccountEvent({
    required this.accountId,
    required this.userId,
  });

  @override
  List<Object?> get props => [accountId, userId];
}
