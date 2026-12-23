import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/sales.dart';

import '../../basket_settings/basket_settings_style.dart' show hairline;
import '../sales_style.dart';
import 'sales_parts.dart';

/// The latest transactions with their status.
class TransactionsCard extends StatelessWidget {
  const TransactionsCard({super.key, required this.transactions});

  final List<SalesTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    return SalesCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Recent Transactions', style: SalesText.heading),
            ),
            const SizedBox(width: 8),
            SalesPill(
              label: 'Live Feed',
              color: SalesColors.softLavender,
              style: SalesText.strong.copyWith(
                fontWeight: FontWeight.w500,
                color: SalesColors.liveFeedText,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              radius: 16,
            ),
          ],
        ),
        const SizedBox(height: 18),
        for (final (i, transaction) in transactions.indexed)
          Container(
            constraints: const BoxConstraints(minHeight: 78),
            decoration: i == transactions.length - 1
                ? null
                : const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: SalesColors.line,
                        width: hairline,
                      ),
                    ),
                  ),
            child: SalesListRow(
              squareColor: AppColors.lavender,
              squareRadius: 14,
              gap: 14,
              name: transaction.customer,
              nameStyle: SalesText.transaction,
              details: '#${transaction.id} · ${transaction.timeLabel}',
              amount: money(transaction.amount),
              amountStyle: SalesText.transaction,
              pillGap: 6,
              pill: SalesPill(
                label: transaction.status.label,
                color: switch (transaction.status) {
                  TransactionStatus.completed => AppColors.sage,
                  TransactionStatus.processing => AppColors.butter,
                  TransactionStatus.review => AppColors.lavender,
                },
                style: SalesText.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
