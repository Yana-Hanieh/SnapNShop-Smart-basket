import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/product_thumb.dart';
import 'package:snapnshop/core/widgets/status_tag.dart';
import 'package:snapnshop/models/order.dart';

/// One order in the list: thumbnails, date, item count, total and budget tag.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.onTap});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 18,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ThumbStack(order.thumbnails, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatDayTime(order.date), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      '${order.itemCount} items · ${order.basketLabel}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(lira(order.total), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  BudgetTag(order),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
