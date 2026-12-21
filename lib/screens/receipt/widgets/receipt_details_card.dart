import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/models/order.dart';

/// White card with the date, store and receipt number, and a "View all items" link.
class ReceiptDetailsCard extends StatelessWidget {
  const ReceiptDetailsCard({super.key, required this.order, this.onViewItems});

  final Order order;
  final VoidCallback? onViewItems;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          _DetailRow(icon: Icons.schedule_rounded, label: 'Date', value: formatDateTime(order.date)),
          const _Line(),
          _DetailRow(icon: Icons.location_on_outlined, label: 'Store', value: order.store),
          const _Line(),
          _DetailRow(icon: Icons.credit_card_rounded, label: 'Receipt no.', value: '#${order.receiptNo}'),
          const _Line(),
          InkWell(
            onTap: onViewItems,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'View all ${order.itemCount} items',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.darkGreen),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.darkGreen),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.charcoal),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16),
    child: Divider(height: 1, color: AppColors.line),
  );
}
