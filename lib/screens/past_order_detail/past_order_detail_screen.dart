import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/core/utils/receipt_export.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/buttons.dart';
import 'package:snapnshop/core/widgets/price_row.dart';
import 'package:snapnshop/models/order.dart';

import 'widgets/item_row.dart';
import 'widgets/order_summary_header.dart';

/// Past order detail screen (design option 1, "full item list").
/// Also opened from the Receipt's "View all items" link.
///
/// Shows a summary, every item grouped by aisle, then the bill.
/// [onShopAgain] is for "Shop this list again".
class PastOrderDetailScreen extends StatelessWidget {
  const PastOrderDetailScreen({super.key, required this.order, this.onShopAgain});

  final Order order;
  final VoidCallback? onShopAgain;

  Future<void> _run(BuildContext context, Future<void> Function(Rect origin) action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action(shareOrigin(context));
    } catch (error) {
      debugPrint('Sharing the receipt failed: $error');
      messenger.showSnackBar(const SnackBar(content: Text('Could not open the share sheet. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.receiptNo}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Share order',
            icon: const Icon(Icons.ios_share_rounded, size: 22),
            onPressed: () => _run(context, (origin) => shareReceiptText(order, origin)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          OrderSummaryHeader(order: order),
          if (order.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'The item list for this order is not available yet.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.muted),
              ),
            ),
          for (final category in ItemCategory.values) ..._categorySection(category),
          const SectionLabel('Bill'),
          AppCard(
            radius: 18,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: [
                PriceRow('Subtotal', lira(order.subtotal)),
                if (order.promoCode != null)
                  PriceRow('Promo · ${order.promoCode}', lira(-order.promoDiscount), promo: true),
                if (order.vat != null) PriceRow('VAT included', lira(order.vat!)),
                const SizedBox(height: 6),
                const DashedDivider(),
                const SizedBox(height: 6),
                PriceRow('Total paid', lira(order.total), total: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 0),
            child: Row(
              children: [
                const Icon(Icons.credit_card_rounded, size: 20, color: AppColors.muted),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Paid with',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.muted),
                  ),
                ),
                Text(order.paidWith, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Receipt',
                icon: Icons.download_rounded,
                onPressed: () => _run(context, (origin) => shareReceiptPdf(order, origin)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: 'Shop this list again',
                icon: Icons.shopping_cart_outlined,
                onPressed: onShopAgain,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "DAIRY & EGGS ... 4 items" label plus a card with its item rows.
  List<Widget> _categorySection(ItemCategory category) {
    final items = order.items.where((i) => i.category == category).toList();
    if (items.isEmpty) return const [];
    return [
      SectionLabel(
        category.label,
        trailing: Text(
          '${items.length} ${items.length == 1 ? 'item' : 'items'}',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
      AppCard(
        radius: 18,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[if (i > 0) const CardDivider(), ItemRow(item: items[i])],
          ],
        ),
      ),
    ];
  }
}
