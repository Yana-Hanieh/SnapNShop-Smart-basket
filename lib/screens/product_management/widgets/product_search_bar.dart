import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../product_management_style.dart';
import 'icon_tile_button.dart';

/// Search field with the dark filter button next to it.
class ProductSearchBar extends StatelessWidget {
  const ProductSearchBar({super.key, required this.onChanged, this.onFilter});

  final ValueChanged<String> onChanged;
  final VoidCallback? onFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: ProductColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: ProductColors.searchBorder,
                  width: 0.635,
                ),
              ),
              child: Row(
                children: [
                  SvgPicture.asset('assets/icons/search.svg'),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      style: ProductText.search,
                      cursorColor: ProductColors.muted,
                      decoration: InputDecoration(
                        hintText: 'Search product name or SKU...',
                        hintStyle: ProductText.search,
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconTileButton(
            tooltip: 'Filter products',
            icon: 'assets/icons/sliders.svg',
            color: ProductColors.filterButton,
            size: const Size.square(50),
            radius: 16,
            onPressed: onFilter,
          ),
        ],
      ),
    );
  }
}
