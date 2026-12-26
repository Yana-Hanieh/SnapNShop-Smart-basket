import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/price_row.dart';
import 'package:snapnshop/core/widgets/product_thumb.dart';
import 'package:snapnshop/models/order.dart';

/// "Basket #07 · 14 items" card. Tap the header to show or hide the price breakdown.
class OrderSummaryCard extends StatefulWidget {
  const OrderSummaryCard({
    super.key,
    required this.basketName,
    required this.itemCount,
    this.thumbnails = const [ProductKind.milk, ProductKind.bread, ProductKind.apple],
    required this.subtotal,
    required this.promoCode,
    required this.promoDiscount,
    required this.vat,
    required this.total,
  });

  final String basketName;
  final int itemCount;
  final List<ProductKind> thumbnails;
  final String subtotal;
  final String? promoCode;
  final String? promoDiscount;
  final String vat;
  final String total;

  @override
  State<OrderSummaryCard> createState() => _OrderSummaryCardState();
}

class _OrderSummaryCardState extends State<OrderSummaryCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                ThumbStack(widget.thumbnails),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.basketName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.itemCount} items · Paid in-app',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.charcoal),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            secondChild: const SizedBox(width: double.infinity),
            firstChild: Column(
              children: [
                const SizedBox(height: 14),
                const CardDivider(),
                const SizedBox(height: 8),
                PriceRow('Subtotal', widget.subtotal),
                if (widget.promoCode != null)
                  PriceRow('Promo · ${widget.promoCode}', widget.promoDiscount!, promo: true),
                PriceRow('VAT (included)', widget.vat),
                const SizedBox(height: 6),
                const DashedDivider(),
                const SizedBox(height: 6),
                PriceRow('Total', widget.total, total: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
