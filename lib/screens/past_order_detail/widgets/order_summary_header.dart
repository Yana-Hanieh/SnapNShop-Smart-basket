import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/status_tag.dart';
import 'package:snapnshop/models/order.dart';

/// Top card: date, basket and card used, budget tag, total and item count.
class OrderSummaryHeader extends StatelessWidget {
  const OrderSummaryHeader({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatLongDateTime(order.date), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  'Basket ${order.basketLabel} · ${order.paidWith}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                BudgetTag(order),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(lira(order.total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text(
                '${order.itemCount} items',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
