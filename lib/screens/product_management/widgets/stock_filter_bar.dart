import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/product.dart';

import '../product_management_style.dart';
import 'icon_tile_button.dart';

/// Stock filter chips and the export button. Scrolls sideways on narrow phones.
class StockFilterBar extends StatelessWidget {
  const StockFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.onExport,
  });

  /// Null means "All Items".
  final StockStatus? selected;
  final ValueChanged<StockStatus?> onSelected;

  /// Called with the export button's place on the screen.
  final ValueChanged<Rect>? onExport;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final status in [null, ...StockStatus.values]) ...[
            _FilterChip(
              label: status?.label ?? 'All Items',
              color: switch (status) {
                null => AppColors.pistachio,
                StockStatus.inStock => AppColors.sage,
                StockStatus.lowStock => AppColors.butter,
                StockStatus.outOfStock => AppColors.lavender,
              },
              textColor: status == null
                  ? ProductColors.card
                  : ProductColors.muted,
              selected: status == selected,
              onPressed: () => onSelected(status),
            ),
            const SizedBox(width: 8),
          ],
          Builder(
            builder: (context) => IconTileButton(
              tooltip: 'Export product data',
              icon: 'assets/icons/download.svg',
              color: AppColors.sage,
              size: const Size(35, 36),
              radius: 13,
              iconOffset: const Offset(3.5, 3),
              onPressed: onExport == null
                  ? null
                  : () {
                      final box = context.findRenderObject()! as RenderBox;
                      onExport!(box.localToGlobal(Offset.zero) & box.size);
                    },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.color,
    required this.textColor,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final Color textColor;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: DecoratedBox(
        // The ring is drawn outside the chip, so selecting never moves things.
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            side: selected
                ? const BorderSide(
                    color: ProductColors.selectedRing,
                    width: 3,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  )
                : BorderSide.none,
          ),
        ),
        child: Material(
          color: color,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text(
                label,
                style: ProductText.chip.copyWith(color: textColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
