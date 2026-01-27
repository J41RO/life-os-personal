import 'package:flutter/material.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/debt_entity.dart';

class DebtCard extends StatelessWidget {
  final DebtEntity debt;
  final VoidCallback onTap;

  const DebtCard({super.key, required this.debt, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final progress = debt.amount > 0
        ? (debt.amount - debt.currentBalance) / debt.amount
        : 1.0;

    final daysRemaining = debt.daysRemaining;

    // Color logic for countdown
    Color timerColor = Colors.green;
    if (daysRemaining < 0) {
      timerColor = Colors.grey; // Overdue/Done? Or Red?
      if (!debt.isPaid) timerColor = Colors.red.shade900;
    } else if (daysRemaining <= 7) {
      timerColor = Colors.red;
    } else if (daysRemaining <= 30) {
      timerColor = Colors.orange;
    }

    final isLend = debt.type == 'lend';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt.contactName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (debt.description != null &&
                            debt.description!.isNotEmpty)
                          Text(
                            debt.description!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: timerColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: timerColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer, size: 16, color: timerColor),
                        const SizedBox(width: 4),
                        Text(
                          debt.isPaid
                              ? 'PAGADO'
                              : (daysRemaining < 0
                                  ? 'VENCIDO'
                                  : '$daysRemaining días'),
                          style: TextStyle(
                            color: timerColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Financials
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pendiente',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        CurrencyFormatter.format(debt.currentBalance,
                            currency: 'COP'), // TODO: Use dynamic currency
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: debt.isPaid ? Colors.green : Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        CurrencyFormatter.format(debt.amount, currency: 'COP'),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: debt.isPaid
                      ? 1.0
                      : progress, // Create visual progress of PAYMENT
                  // If I borrow 1000 and current is 800, I paid 200. Progress 0.2
                  backgroundColor: Colors.grey[800],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    debt.isPaid
                        ? Colors.green
                        : (isLend ? Colors.greenAccent : Colors.redAccent),
                  ),
                  minHeight: 8,
                ),
              ),

              if (debt.interestRate != null && debt.interestRate! > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Interés ${debt.interestRate}% anual ≈ ${CurrencyFormatter.format(debt.estimatedInterest, currency: 'COP')}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: Colors.amber),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
