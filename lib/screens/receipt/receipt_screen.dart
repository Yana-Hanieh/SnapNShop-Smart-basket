import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/core/utils/receipt_export.dart';
import 'package:snapnshop/core/widgets/buttons.dart';
import 'package:snapnshop/models/order.dart';

import 'widgets/highlight_banner.dart';
import 'widgets/receipt_details_card.dart';
import 'widgets/receipt_hero.dart';

/// Receipt screen (design option 2, "celebration summary").
/// Shown right after a successful payment.
///
/// [onViewItems] opens the full item list (Past order detail screen).
/// [onDone] leaves the receipt ("Back to home").
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.order, this.onViewItems, this.onDone});

  final Order order;
  final VoidCallback? onViewItems;
  final VoidCallback? onDone;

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
    final saved = order.promoDiscount;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Share receipt',
            icon: const Icon(Icons.ios_share_rounded, size: 22),
            onPressed: () => _run(context, (origin) => shareReceiptText(order, origin)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        children: [
          ReceiptHero(order: order),
          if (saved > 0) ...[
            const SizedBox(height: 12),
            HighlightBanner(
              color: AppColors.butter,
              icon: const Text('₺', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              title: 'You saved ${lira(saved)} today',
              subtitle: [
                if (order.promoCode != null) '${order.promoCode} promo',
                if (order.budgetLeft != null && !order.overBudget) 'and ${lira(order.budgetLeft!)} under budget',
              ].join(' · '),
              subtitleColor: const Color(0xFF6B5A2E),
            ),
          ],
          if (order.pointsEarned > 0) ...[
            const SizedBox(height: 12),
            HighlightBanner(
              color: AppColors.lavender,
              icon: const Icon(Icons.star_rounded, size: 18, color: AppColors.charcoal),
              title: '+${order.pointsEarned} SnapPoints earned',
              subtitle: order.pointsBalance == null ? null : 'You now have ${order.pointsBalance} points',
              subtitleColor: const Color(0xFF5C4E63),
            ),
          ],
          const SizedBox(height: 12),
          ReceiptDetailsCard(order: order, onViewItems: onViewItems),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Save PDF',
                icon: Icons.download_rounded,
                onPressed: () => _run(context, (origin) => shareReceiptPdf(order, origin)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(label: 'Back to home', onPressed: onDone),
            ),
          ],
        ),
      ),
    );
  }
}
