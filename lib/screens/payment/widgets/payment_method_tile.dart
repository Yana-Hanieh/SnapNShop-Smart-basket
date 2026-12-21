import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/payment_method.dart';
import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/brand_logo.dart';

/// One row in the payment method list, with a radio on the right.
class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({super.key, required this.method, required this.selected, required this.onTap});

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.sage.withValues(alpha: 0.45) : AppColors.white,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                BrandLogo(method.brand),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(method.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      if (method.subtitle != null)
                        Text(
                          method.subtitle!,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.muted),
                        ),
                    ],
                  ),
                ),
                _Radio(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? AppColors.pistachio : AppColors.radioOff, width: selected ? 7 : 2),
      ),
    );
  }
}

/// "+ Add debit or credit card" row at the end of the list.
class AddCardTile extends StatelessWidget {
  const AddCardTile({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.pistachio, width: 1.5),
                ),
                child: const Icon(Icons.add, size: 18, color: AppColors.darkGreen),
              ),
              const SizedBox(width: 12),
              const Text(
                'Add debit or credit card',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.darkGreen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
