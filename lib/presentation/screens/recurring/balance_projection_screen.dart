import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../bloc/recurring/recurring_bloc.dart';
import '../../bloc/recurring/recurring_state.dart';
import '../../bloc/account/account_bloc.dart';
import '../../bloc/account/account_state.dart';
import '../../../domain/entities/recurring_transaction_entity.dart';
import '../../../core/utils/currency_formatter.dart';

class BalanceProjectionScreen extends StatefulWidget {
  final int userId;
  const BalanceProjectionScreen({super.key, required this.userId});

  @override
  State<BalanceProjectionScreen> createState() =>
      _BalanceProjectionScreenState();
}

class _BalanceProjectionScreenState extends State<BalanceProjectionScreen> {
  static const int _daysToProject = 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proyección a 30 Días')),
      body: BlocBuilder<AccountBloc, AccountState>(
        builder: (context, accountState) {
          if (accountState is! AccountsLoaded &&
              accountState is! TotalBalanceLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          double currentBalance = 0;
          if (accountState is AccountsLoaded) {
            currentBalance = accountState.totalBalance;
          } else if (accountState is TotalBalanceLoaded) {
            currentBalance = accountState.totalBalance;
          }

          return BlocBuilder<RecurringBloc, RecurringState>(
            builder: (context, recurringState) {
              if (recurringState.status == RecurringStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              // Calculate projection
              final dataPoints = _calculateProjection(
                  currentBalance, recurringState.recurringTransactions);

              if (dataPoints.isEmpty) {
                return const Center(child: Text('No hay datos suficientes'));
              }

              final endBalance = dataPoints.last.y;
              final diff = endBalance - currentBalance;
              final color = diff >= 0 ? Colors.green : Colors.red;

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Summary Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text('Saldo Estimado en 30 días',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(
                              CurrencyFormatter.format(endBalance,
                                  currency: 'COP'),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                      color: color,
                                      fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${diff >= 0 ? '+' : ''}${CurrencyFormatter.format(diff, currency: 'COP')}',
                              style: TextStyle(color: color),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Chart
                    Expanded(
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: true),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(
                                  showTitles:
                                      false), // Hide amounts on Y to avoid clutter
                            ),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, meta) {
                                  // Show one label every 5 days
                                  if (val.toInt() % 5 != 0) {
                                    return const SizedBox.shrink();
                                  }
                                  final date = DateTime.now()
                                      .add(Duration(days: val.toInt()));
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                        DateFormat('dd/MM').format(date),
                                        style: const TextStyle(fontSize: 10)),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(
                              show: true,
                              border: Border.all(
                                  color: Colors.grey.withValues(alpha: 0.2))),
                          lineBarsData: [
                            LineChartBarData(
                              spots: dataPoints,
                              isCurved: true,
                              color: Colors.amber,
                              barWidth: 3,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.amber.withValues(alpha: 0.1),
                              ),
                            ),
                          ],
                          lineTouchData: LineTouchData(
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipItems: (touchedSpots) {
                                return touchedSpots.map((spot) {
                                  final date = DateTime.now()
                                      .add(Duration(days: spot.x.toInt()));
                                  return LineTooltipItem(
                                    '${DateFormat('dd MMM').format(date)}\n${CurrencyFormatter.format(spot.y, currency: 'COP')}',
                                    const TextStyle(color: Colors.white),
                                  );
                                }).toList();
                              },
                              tooltipRoundedRadius: 8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  List<FlSpot> _calculateProjection(
      double startBalance, List<RecurringTransactionEntity> transactions) {
    final points = <FlSpot>[];
    // Map of Day Offset -> Net Change
    final dailyChanges = <int, double>{};

    final now = DateTime.now();
    // Normalize now to start of day
    final startOfDay = DateTime(now.year, now.month, now.day);

    for (var tx in transactions) {
      if (!tx.isActive) continue;

      DateTime current = tx.nextRunDate;
      // Normalize
      current = DateTime(current.year, current.month, current.day);

      // Optimization: if nextRun is way future, skip
      if (current
          .isAfter(startOfDay.add(const Duration(days: _daysToProject)))) {
        continue;
      }

      // If in past, logic depends on if your app auto-processes past dues.
      // Assuming only future projection from "Next Run".

      while (current.difference(startOfDay).inDays <= _daysToProject) {
        final diff = current.difference(startOfDay).inDays;
        if (diff >= 0) {
          double amount = tx.isExpense ? -tx.amount : tx.amount;
          dailyChanges[diff] = (dailyChanges[diff] ?? 0) + amount;
        }

        // Next
        switch (tx.frequency) {
          case Frequency.daily:
            current = current.add(const Duration(days: 1));
            break;
          case Frequency.weekly:
            current = current.add(const Duration(days: 7));
            break;
          case Frequency.biweekly:
            current = current.add(const Duration(days: 14));
            break;
          case Frequency.monthly:
            current = DateTime(current.year, current.month + 1, current.day);
            break;
          case Frequency.quarterly:
            current = DateTime(current.year, current.month + 3, current.day);
            break;
          case Frequency.yearly:
            current = DateTime(current.year + 1, current.month, current.day);
            break;
        }
      }
    }

    double runningBalance = startBalance;
    // Add initial point
    points.add(FlSpot(0, runningBalance));

    for (int i = 1; i <= _daysToProject; i++) {
      if (dailyChanges.containsKey(i)) {
        runningBalance += dailyChanges[i]!;
      }
      points.add(FlSpot(i.toDouble(), runningBalance));
    }

    return points;
  }
}
