import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

/// Datos para el gráfico de tendencia
class BudgetTrendData {
  final List<DailySpending> dailySpending;
  final double budgetLimit;
  final int totalDays;
  final int daysElapsed;

  const BudgetTrendData({
    required this.dailySpending,
    required this.budgetLimit,
    required this.totalDays,
    required this.daysElapsed,
  });

  /// Gasto acumulado hasta hoy
  double get totalSpent => dailySpending.fold(0.0, (sum, d) => sum + d.amount);

  /// Presupuesto diario ideal
  double get idealDailyBudget => budgetLimit / totalDays;

  /// Genera puntos para la línea de gasto acumulado
  List<FlSpot> get spendingSpots {
    final spots = <FlSpot>[const FlSpot(0, 0)];
    double accumulated = 0;

    for (int i = 0; i < dailySpending.length; i++) {
      accumulated += dailySpending[i].amount;
      spots.add(FlSpot((i + 1).toDouble(), accumulated));
    }

    return spots;
  }

  /// Genera puntos para la línea de presupuesto ideal
  List<FlSpot> get idealSpots {
    return [
      const FlSpot(0, 0),
      FlSpot(totalDays.toDouble(), budgetLimit),
    ];
  }
}

class DailySpending {
  final DateTime date;
  final double amount;

  const DailySpending({required this.date, required this.amount});
}

class BudgetTrendChart extends StatelessWidget {
  final BudgetTrendData data;
  final double height;
  final bool showLabels;
  final bool compact;

  const BudgetTrendChart({
    super.key,
    required this.data,
    this.height = 120,
    this.showLabels = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final spendingSpots = data.spendingSpots;
    final idealSpots = data.idealSpots;

    // Determinar el color basado en si está por encima o debajo del ideal
    final isOverBudget = data.totalSpent > (data.idealDailyBudget * data.daysElapsed);
    final spendingColor = isOverBudget ? Colors.redAccent : Colors.greenAccent;

    // Calcular max Y para el gráfico
    final maxSpent = spendingSpots.isNotEmpty
        ? spendingSpots.map((s) => s.y).reduce((a, b) => a > b ? a : b)
        : 0.0;
    final maxY = (maxSpent > data.budgetLimit ? maxSpent : data.budgetLimit) * 1.1;

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: !compact,
            drawVerticalLine: false,
            horizontalInterval: data.budgetLimit / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.white.withValues(alpha: 0.05),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: showLabels && !compact,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: showLabels && !compact,
                reservedSize: 22,
                interval: (data.totalDays / 4).ceilToDouble(),
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value == data.totalDays) {
                    return Text(
                      value == 0 ? '1' : '${data.totalDays}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 10,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: showLabels && !compact,
                reservedSize: 45,
                interval: data.budgetLimit / 2,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Text(
                    _formatCompact(value),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 9,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: data.totalDays.toDouble(),
          minY: 0,
          maxY: maxY,
          lineTouchData: LineTouchData(
            enabled: !compact,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => const Color(0xFF2D2D2D),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final isIdeal = spot.barIndex == 1;
                  return LineTooltipItem(
                    isIdeal ? 'Ideal: ' : 'Gastado: ',
                    TextStyle(
                      color: isIdeal ? Colors.blueAccent : spendingColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    children: [
                      TextSpan(
                        text: _formatCurrency(spot.y),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            // Línea de gasto real (acumulado)
            LineChartBarData(
              spots: spendingSpots,
              isCurved: true,
              curveSmoothness: 0.2,
              color: spendingColor,
              barWidth: compact ? 2 : 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: !compact,
                getDotPainter: (spot, percent, barData, index) {
                  // Solo mostrar punto en el último día
                  if (index == spendingSpots.length - 1) {
                    return FlDotCirclePainter(
                      radius: 4,
                      color: spendingColor,
                      strokeWidth: 2,
                      strokeColor: Colors.white,
                    );
                  }
                  return FlDotCirclePainter(
                    radius: 0,
                    color: Colors.transparent,
                    strokeWidth: 0,
                    strokeColor: Colors.transparent,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    spendingColor.withValues(alpha: 0.3),
                    spendingColor.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            // Línea de presupuesto ideal (punteada)
            LineChartBarData(
              spots: idealSpots,
              isCurved: false,
              color: Colors.blueAccent.withValues(alpha: 0.5),
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              dashArray: [5, 5],
            ),
            // Línea del límite (horizontal)
            LineChartBarData(
              spots: [
                FlSpot(0, data.budgetLimit),
                FlSpot(data.totalDays.toDouble(), data.budgetLimit),
              ],
              isCurved: false,
              color: Colors.redAccent.withValues(alpha: 0.3),
              barWidth: 1,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              dashArray: [3, 3],
            ),
          ],
          extraLinesData: ExtraLinesData(
            verticalLines: [
              // Línea vertical para el día actual
              if (data.daysElapsed < data.totalDays)
                VerticalLine(
                  x: data.daysElapsed.toDouble(),
                  color: Colors.white.withValues(alpha: 0.2),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                  label: VerticalLineLabel(
                    show: !compact,
                    alignment: Alignment.topRight,
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 9,
                    ),
                    labelResolver: (_) => 'Hoy',
                  ),
                ),
            ],
          ),
        ),
        duration: const Duration(milliseconds: 300),
      ),
    );
  }

  String _formatCompact(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  String _formatCurrency(double value) {
    final format = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return format.format(value);
  }
}
