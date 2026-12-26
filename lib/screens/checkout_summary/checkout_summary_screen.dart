
import 'package:material_ui/material_ui.dart';
import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/app_bottom_nav.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/data/sample_orders.dart';
import 'package:snapnshop/models/order.dart';

class CheckoutSummaryScreen extends StatelessWidget {
  const CheckoutSummaryScreen({
    super.key,
    this.order,
    this.onPayWithCard,
    this.onNavigationTap,
  });

  /// The basket being paid for. Defaults to the demo basket.
  final Order? order;

  final VoidCallback? onPayWithCard;
  final ValueChanged<int>? onNavigationTap;

  @override
  Widget build(BuildContext context) {
    final order = this.order ?? latestOrder;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Checkout Summary',
          style: TextStyle(
            color: AppColors.charcoal,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              radius: 18,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _SummaryRow(label: 'Subtotal', amount: lira(order.subtotal)),
                  const SizedBox(height: 18),
                  _SummaryRow(
                    label: order.promoCode == null ? 'Promo Discount' : 'Promo Discount (${order.promoCode})',
                    amount: lira(-order.promoDiscount),
                    amountColor: AppColors.darkGreen,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Divider(),
                  ),
                  _SummaryRow(
                    label: 'Total Amount',
                    amount: lira(order.total),
                    isTotal: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Payment Method',
              style: TextStyle(
                color: AppColors.charcoal,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              radius: 18,
              padding: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onPayWithCard,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.credit_card_rounded,
                          color: AppColors.sage,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Pay with card',
                          style: TextStyle(
                            color: AppColors.charcoal,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: onNavigationTap ?? (_) {},
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.amount,
    this.amountColor,
    this.isTotal = false,
  });

  final String label;
  final String amount;
  final Color? amountColor;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.charcoal,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: TextStyle(
                color: amountColor ?? AppColors.charcoal,
                fontSize: isTotal ? 18 : 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
