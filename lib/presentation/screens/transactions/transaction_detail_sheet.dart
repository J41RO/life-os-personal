import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/presentation/core/utils/category_icon_mapper.dart';

class TransactionDetailSheet extends StatelessWidget {
  final Transaction transaction;
  final Category? category;
  final Category? parentCategory;
  final Account? account;
  final Account? toAccount;
  final VoidCallback? onDelete;

  const TransactionDetailSheet({
    super.key,
    required this.transaction,
    this.category,
    this.parentCategory,
    this.account,
    this.toAccount,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final isTransfer = transaction.type == TransactionType.transfer;

    final copFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: r'$',
      decimalDigits: 0,
    );

    final accentColor = isIncome
        ? Colors.greenAccent
        : isTransfer
        ? Colors.blueAccent
        : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 32),

          // Amount
          Text(
            transaction.type == TransactionType.expense
                ? 'PAGO REALIZADO'
                : transaction.type == TransactionType.income
                ? 'INGRESO RECIBIDO'
                : 'TRANSFERENCIA',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${isIncome ? '+' : '-'}${copFormat.format(transaction.amount)}',
            style: TextStyle(
              color: accentColor,
              fontSize: 40,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 32),

          // Details Grid/List
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              children: [
                if (!isTransfer)
                  _buildDetailRow(
                    label: parentCategory != null ? 'Categoría' : 'Categoría',
                    value: parentCategory != null
                        ? '${parentCategory!.name} > ${category?.name}'
                        : (category?.name ?? 'Sin categoría'),
                    icon: CategoryIconMapper.getIcon(category?.iconCode),
                    iconColor: category?.colorHex != null
                        ? Color(
                            int.parse(
                              category!.colorHex!.replaceAll('#', '0xFF'),
                            ),
                          )
                        : Colors.grey,
                  ),
                if (!isTransfer)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Colors.white10),
                  ),
                _buildDetailRow(
                  label: isTransfer ? 'Desde Cuenta' : 'Cuenta/Método',
                  value: account?.name ?? 'Cuenta desconocida',
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: const Color(0xFF6366F1),
                ),
                if (isTransfer) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Colors.white10),
                  ),
                  _buildDetailRow(
                    label: 'Hacia Cuenta',
                    value: toAccount?.name ?? 'Cuenta desconocida',
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: Colors.blueAccent,
                  ),
                ],
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.white10),
                ),
                _buildDetailRow(
                  label: 'Fecha',
                  value: DateFormat(
                    'EEEE, dd MMMM yyyy',
                    'es_CO',
                  ).format(transaction.date),
                  icon: Icons.calendar_today_outlined,
                ),
              ],
            ),
          ),

          if (transaction.note?.isNotEmpty == true) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'NOTA',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    transaction.note ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Delete Button
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                onDelete?.call();
              },
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              label: const Text(
                'Eliminar Transacción',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Colors.redAccent.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    required IconData icon,
    Color iconColor = Colors.grey,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
