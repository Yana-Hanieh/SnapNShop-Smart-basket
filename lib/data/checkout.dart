import 'package:snapnshop/models/order.dart';

// Turns what is in the live cart into an order, so Checkout summary, Payment,
// Receipt and Order history all show the same numbers. The backend will do
// this next semester; the rules below are the demo's.

/// Promo code applied automatically in the demo.
const demoPromoCode = 'FRESH10';

/// The promo takes this much off when the basket is at least [promoMinimum].
const demoPromoDiscount = 12.0;
const promoMinimum = 100.0;

/// Shopping budget per trip, used for "under budget" on the receipt.
const tripBudget = 500.0;

/// Points the customer had before this trip.
const startingPoints = 320;

/// Builds the order for [items] in basket [basketNo].
Order buildOrder(List<OrderItem> items, {int basketNo = 7, DateTime? now}) {
  final date = now ?? DateTime.now();
  final subtotal = _round(items.fold(0.0, (sum, i) => sum + i.lineTotal));
  final discount = subtotal >= promoMinimum ? demoPromoDiscount : 0.0;
  final total = _round(subtotal - discount);
  final points = total ~/ 10;
  final kinds = <ProductKind>[];
  for (final item in items) {
    if (!kinds.contains(item.kind) && kinds.length < 3) kinds.add(item.kind);
  }
  return Order(
    receiptNo: 'SNS-${100000 + (date.millisecondsSinceEpoch ~/ 1000) % 900000}',
    basketNo: basketNo,
    date: date,
    itemCount: items.length,
    total: total,
    paidWith: '',
    thumbnails: kinds,
    items: List.unmodifiable(items),
    promoCode: discount > 0 ? demoPromoCode : null,
    promoDiscount: discount,
    vat: _round(total / 11), // 10% VAT is included in the price
    budgetLeft: _round(tripBudget - total),
    pointsEarned: points,
    pointsBalance: startingPoints + points,
  );
}

double _round(double value) => (value * 100).roundToDouble() / 100;
