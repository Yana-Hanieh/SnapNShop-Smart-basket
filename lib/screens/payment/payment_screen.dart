import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/data/sample_orders.dart';
import 'package:snapnshop/models/order.dart';
import 'package:snapnshop/models/payment_method.dart';
import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/buttons.dart';

import 'widgets/add_card_sheet.dart';
import 'widgets/extra_toggle_tile.dart';
import 'widgets/order_summary_card.dart';
import 'widgets/payment_method_tile.dart';

/// Payment screen (design B3).
///
/// Shows [order] (defaults to the demo basket). [onPaid] is called after a
/// successful payment with the name of the method used, e.g. "Visa •••• 4821".
/// Use it to open the Receipt screen.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, this.order, this.onPaid});

  final Order? order;
  final ValueChanged<String>? onPaid;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  Order get _order => widget.order ?? latestOrder;

  // Example data. Replace with the real basket and saved cards later.
  final List<PaymentMethod> _methods = [
    const PaymentMethod(brand: PaymentBrand.visa, title: 'Visa •••• 4821', subtitle: 'Expires 08/29'),
    const PaymentMethod(brand: PaymentBrand.mastercard, title: 'Mastercard •••• 1907', subtitle: 'Expires 02/28'),
    const PaymentMethod(brand: PaymentBrand.applePay, title: 'Apple Pay'),
    const PaymentMethod(brand: PaymentBrand.googlePay, title: 'Google Pay'),
  ];
  int _selected = 0;
  bool _earnPoints = true;
  bool _emailReceipt = false;
  bool _paying = false;

  Future<void> _addCard() async {
    final card = await showAddCardSheet(context);
    if (card == null) return;
    setState(() {
      _methods.insert(0, card);
      _selected = 0;
    });
  }

  Future<void> _pay() async {
    setState(() => _paying = true);
    await Future.delayed(const Duration(seconds: 2)); // Fake payment for the frontend demo.
    if (!mounted) return;
    setState(() => _paying = false);
    if (widget.onPaid != null) {
      widget.onPaid!(_methods[_selected].title);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Paid with ${_methods[_selected].title}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          OrderSummaryCard(
            basketName: 'Basket ${_order.basketLabel}',
            itemCount: _order.itemCount,
            thumbnails: _order.thumbnails,
            subtotal: lira(_order.subtotal),
            promoCode: _order.promoCode,
            promoDiscount: _order.promoCode == null ? null : lira(-_order.promoDiscount),
            vat: lira(_order.vat ?? 0),
            total: lira(_order.total),
          ),
          const SectionLabel('Payment method'),
          AppCard(
            child: Column(
              children: [
                for (var i = 0; i < _methods.length; i++) ...[
                  PaymentMethodTile(
                    method: _methods[i],
                    selected: i == _selected,
                    onTap: () => setState(() => _selected = i),
                  ),
                  const CardDivider(),
                ],
                AddCardTile(onTap: _addCard),
              ],
            ),
          ),
          const SectionLabel('Extras'),
          AppCard(
            child: Column(
              children: [
                ExtraToggleTile(
                  icon: Icons.star_border_rounded,
                  iconBackground: AppColors.butter,
                  title: 'Earn ${_order.pointsEarned} SnapPoints',
                  subtitle: 'Added after payment',
                  value: _earnPoints,
                  onChanged: (v) => setState(() => _earnPoints = v),
                ),
                const CardDivider(),
                ExtraToggleTile(
                  icon: Icons.mail_outline_rounded,
                  iconBackground: AppColors.lavender,
                  title: 'Email me the receipt',
                  subtitle: 'r•••@mail.com',
                  value: _emailReceipt,
                  onChanged: (v) => setState(() => _emailReceipt = v),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text.rich(
              TextSpan(
                text: 'By paying you agree to the ',
                children: [
                  TextSpan(
                    text: 'Terms of Sale',
                    style: TextStyle(color: AppColors.charcoal, decoration: TextDecoration.underline),
                  ),
                ],
              ),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted),
            ),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Pay now',
              amount: lira(_order.total),
              icon: Icons.lock_outline_rounded,
              loading: _paying,
              onPressed: _pay,
            ),
          ],
        ),
      ),
    );
  }
}
