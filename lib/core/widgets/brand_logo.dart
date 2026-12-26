import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/payment_method.dart';
import 'package:snapnshop/core/theme/app_colors.dart';

/// Small 44x30 card-brand badge drawn in code (no image assets needed).
class BrandLogo extends StatelessWidget {
  const BrandLogo(this.brand, {super.key});

  final PaymentBrand brand;

  @override
  Widget build(BuildContext context) {
    final isApple = brand == PaymentBrand.applePay;
    return Container(
      width: 44,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isApple ? Colors.black : AppColors.white,
        borderRadius: BorderRadius.circular(6),
        border: isApple ? null : Border.all(color: AppColors.line),
      ),
      child: switch (brand) {
        PaymentBrand.visa => const Text(
          'VISA',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            color: Color(0xFF1A1F71),
          ),
        ),
        PaymentBrand.mastercard => const SizedBox(
          width: 28,
          height: 18,
          child: Stack(
            children: [
              Positioned(left: 3, top: 2, child: _Dot(Color(0xFFEB001B))),
              Positioned(left: 11, top: 2, child: _Dot(Color(0xE6F79E1B))),
            ],
          ),
        ),
        PaymentBrand.applePay => const FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.apple, color: Colors.white, size: 13),
              Text(
                'Pay',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ],
          ),
        ),
        PaymentBrand.googlePay => const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'G ',
                style: TextStyle(color: Color(0xFF4285F4)),
              ),
              TextSpan(
                text: 'Pay',
                style: TextStyle(color: AppColors.charcoal),
              ),
            ],
          ),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
      },
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
