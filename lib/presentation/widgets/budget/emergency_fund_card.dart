import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/emergency_fund_status.dart';

class EmergencyFundCard extends StatelessWidget {
  final EmergencyFundStatus status;

  const EmergencyFundCard({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status.monthlyAverageSpent <= 0) {
      return const SizedBox.shrink();
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (status.currentCoverageMonths < 1) {
      statusColor = Colors.redAccent;
      statusText = 'Crítico';
      statusIcon = Icons.warning_amber_rounded;
    } else if (status.currentCoverageMonths < 3) {
      statusColor = Colors.orangeAccent;
      statusText = 'Vulnerable';
      statusIcon = Icons.shield_outlined;
    } else if (status.currentCoverageMonths < status.targetMonths) {
      statusColor = Colors.amber;
      statusText = 'En camino';
      statusIcon = Icons.trending_up;
    } else {
      statusColor = Colors.greenAccent;
      statusText = 'Cubierto';
      statusIcon = Icons.verified_user_outlined;
    }

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Card(
        elevation: 4,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: const Color(0xFF1E1E1E),
        child: ExpansionTile(
          initiallyExpanded: false,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: const Icon(Icons.savings_outlined, color: Colors.blueAccent),
          title: Row(
            children: [
              const Text(
                'Fondo de Emergencia',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      status.levelName.isNotEmpty
                          ? status.levelName
                          : statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          trailing: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.white54,
            size: 24,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 12),
                  if (status.advice != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              status.advice!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        status.currentCoverageMonths.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6, left: 4),
                        child: Text(
                          'Meses de cobertura',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    status.isDiscoveryPhase
                        ? 'Analizando tus hábitos de gasto...'
                        : 'Basado en gasto promedio de ${currencyFormat.format(status.monthlyAverageSpent)}/mes',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  if (!status.isDiscoveryPhase) ...[
                    if (status.amountNeededForTarget > 0) ...[
                      LinearProgressIndicator(
                        value:
                            (status.currentCoverageMonths / status.targetMonths)
                                .clamp(0.0, 1.0),
                        backgroundColor: Colors.grey[900],
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Objetivo: ${status.targetMonths.toInt()} meses. Faltan ${currencyFormat.format(status.amountNeededForTarget)}',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ] else
                      const Text(
                        '¡Felicidades! Has alcanzado tu meta de seguridad financiera.',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
