import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/order.dart';

/// Small rounded square with a product icon on a soft tint.
class ProductThumb extends StatelessWidget {
  const ProductThumb(this.kind, {super.key, this.size = 40, this.border = false});

  final ProductKind kind;
  final double size;

  /// White outline, used when thumbnails overlap.
  final bool border;

  static (IconData, Color) look(ProductKind kind) => switch (kind) {
    ProductKind.milk => (Icons.local_drink_outlined, AppColors.tintBlue),
    ProductKind.cheese => (Icons.change_history_rounded, AppColors.tintYellow),
    ProductKind.egg => (Icons.egg_outlined, AppColors.tintYellow),
    ProductKind.bread => (Icons.bakery_dining_outlined, AppColors.tintYellow),
    ProductKind.apple => (Icons.apple, AppColors.tintRed),
    ProductKind.leaf => (Icons.eco_outlined, AppColors.tintGreen),
    ProductKind.jar => (Icons.kitchen_outlined, AppColors.tintLavender),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, tint) = look(kind);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: border ? Border.all(color: AppColors.white, width: 2) : null,
      ),
      child: Icon(icon, size: size * 0.5, color: AppColors.charcoal),
    );
  }
}

/// Two or three overlapping product thumbnails ("what was in this basket").
class ThumbStack extends StatelessWidget {
  const ThumbStack(this.kinds, {super.key, this.size = 36});

  final List<ProductKind> kinds;
  final double size;

  @override
  Widget build(BuildContext context) {
    final step = size * 0.72;
    return SizedBox(
      width: size + step * (kinds.length - 1),
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < kinds.length; i++)
            Positioned(
              left: i * step,
              child: ProductThumb(kinds[i], size: size, border: true),
            ),
        ],
      ),
    );
  }
}
