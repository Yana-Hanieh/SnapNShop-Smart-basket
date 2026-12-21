import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

/// One line of a bill: "Subtotal ........ ₺498.75".
/// [promo] shows the value in a butter pill; [total] makes the row bold.
class PriceRow extends StatelessWidget {
  const PriceRow(this.label, this.value, {super.key, this.promo = false, this.total = false});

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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: style, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          promo
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                  decoration: BoxDecoration(color: AppColors.butter, borderRadius: BorderRadius.circular(99)),
                  child: Text(
                    value,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.charcoal),
                  ),
                )
              : Text(value, style: style),
        ],
      ),
    );
  }
}
