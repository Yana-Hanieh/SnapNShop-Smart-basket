import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/app_card.dart';

/// "Basket #07 · 14 items" card. Tap the header to show or hide the price breakdown.
class OrderSummaryCard extends StatefulWidget {
  const OrderSummaryCard({
    super.key,
    required this.basketName,
    required this.itemCount,
    required this.subtotal,
    required this.promoCode,
    required this.promoDiscount,
    required this.vat,
    required this.total,
  });

  final String basketName;
  final int itemCount;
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
            child: Row(children: [
              const _ThumbStack(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.basketName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${widget.itemCount} items · Paid in-app',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted)),
                ]),
              ),
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.charcoal),
              ),
            ]),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            secondChild: const SizedBox(width: double.infinity),
            firstChild: Column(children: [
              const SizedBox(height: 14),
              const CardDivider(),
              const SizedBox(height: 8),
              _PriceRow('Subtotal', widget.subtotal),
              if (widget.promoCode != null) _PriceRow('Promo · ${widget.promoCode}', widget.promoDiscount!, promo: true),
              _PriceRow('VAT (included)', widget.vat),
              const SizedBox(height: 6),
              const DashedDivider(),
              const SizedBox(height: 6),
              _PriceRow('Total', widget.total, total: true),
            ]),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.value, {this.promo = false, this.total = false});

  final String label;
  final String value;
  final bool promo;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final style = total
        ? const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.charcoal)
        : const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF55584B));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Text(label, style: style, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        promo
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(color: AppColors.butter, borderRadius: BorderRadius.circular(99)),
                child: Text(value,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.charcoal)),
              )
            : Text(value, style: style),
      ]),
    );
  }
}

/// Three overlapping product thumbnails.
class _ThumbStack extends StatelessWidget {
  const _ThumbStack();

  static const _items = [
    (Icons.local_drink_outlined, AppColors.tintBlue),
    (Icons.bakery_dining_outlined, AppColors.tintYellow),
    (Icons.apple, AppColors.tintRed),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36 + 26.0 * (_items.length - 1),
      height: 36,
      child: Stack(children: [
        for (var i = 0; i < _items.length; i++)
          Positioned(
            left: i * 26.0,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _items[i].$2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.white, width: 2),
              ),
              child: Icon(_items[i].$1, size: 18, color: AppColors.charcoal),
            ),
          ),
      ]),
    );
  }
}
