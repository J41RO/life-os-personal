import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart';
import 'package:get_it/get_it.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/currency_formatter.dart';

/// Card widget to display summary of an account
class AccountCard extends StatelessWidget {
  /// The account entity
  final AccountEntity account;

  /// The user's home currency (optional)
  final String? homeCurrency;

  /// Constructor
  const AccountCard({
    super.key,
    required this.account,
    this.homeCurrency,
  });

  IconData _getAccountIcon(String type) {
    switch (type.toLowerCase()) {
      case 'bank':
        return Icons.account_balance;
      case 'cash':
        return Icons.attach_money;
      case 'credit':
        return Icons.credit_card;
      case 'savings':
        return Icons.savings;
      case 'investment':
        return Icons.trending_up;
      default:
        return Icons.account_balance_wallet;
    }
  }

  String _formatCurrency(double amount) {
    try {
      return CurrencyFormatter.format(amount, currency: account.currency);
    } catch (e) {
      return amount.toStringAsFixed(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    _getAccountIcon(account.type),
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  if (!account.isActive)
                    const Icon(
                      Icons.block,
                      color: Colors.red,
                      size: 16,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                account.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                _formatCurrency(account.balance),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Text(
                account.currency,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              if (homeCurrency != null && account.currency != homeCurrency)
                _buildConvertedBalance(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConvertedBalance(BuildContext context) {
    // We need TransactionRepository to fetch rate.
    // Assuming we can access it via GetIt or similar.
    // For now, let's use a FutureBuilder with a direct call if possible,
    // or we might need to rely on parent passing the converted value.
    // Given the constraints, let's try to find TransactionRepository.
    // Ideally this logic belongs in Bloc, but valid for "smart" widget in this context.

    // We will use GetIt to get repository.
    final repo = GetIt.I<TransactionRepository>();

    return FutureBuilder<Either<Failure, double>>(
      future: repo.getExchangeRate(from: account.currency, to: homeCurrency!),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return snapshot.data!.fold(
            (failure) => const SizedBox.shrink(),
            (rate) {
              final converted = account.balance * rate;
              return Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  '≈ ${CurrencyFormatter.format(converted, currency: homeCurrency!)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox(
          height: 10,
          width: 10,
          child: CircularProgressIndicator(strokeWidth: 1),
        );
      },
    );
  }
}
