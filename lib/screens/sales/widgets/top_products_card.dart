import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/sales.dart';

import '../../basket_settings/basket_settings_style.dart' show hairline;
import '../../product_management/product_management_format.dart';
import '../sales_style.dart';
import 'sales_parts.dart';

/// The three best sellers. "See All" shows the rest of the list.
class TopProductsCard extends StatefulWidget {
  const TopProductsCard({super.key, required this.products});

  final List<ProductSales> products;

  @override
  State<TopProductsCard> createState() => _TopProductsCardState();
}

class _TopProductsCardState extends State<TopProductsCard> {
  static const _shortLength = 3;
  static const _squareColors = [
    AppColors.pistachio,
    AppColors.butter,
    AppColors.lavender,
  ];

  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final products = widget.products;
    final visible = _showAll ? products : products.take(_shortLength);
    return SalesCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Top Performing Products', style: SalesText.heading),
            ),
            if (products.length > _shortLength) ...[
              const SizedBox(width: 8),
              SalesPill(
                label: _showAll ? 'Show Less' : 'See All',
                color: SalesColors.seeAllButton,
                style: SalesText.strong,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                radius: 16,
                onPressed: () => setState(() => _showAll = !_showAll),
              ),
            ],
          ],
        ),
        const SizedBox(height: 7),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              for (final (i, product) in visible.indexed)
                Container(
                  constraints: const BoxConstraints(minHeight: 87),
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: SalesColors.productTile,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: SalesColors.line,
                      width: hairline,
                    ),
                  ),
                  child: SalesListRow(
                    squareColor: _squareColors[i % _squareColors.length],
                    squareRadius: 15,
                    gap: 11,
                    name: product.name,
                    nameStyle: SalesText.productName,
                    details:
                        '${counted(product.unitsSold, 'unit', 'units')} sold',
                    amount: money(product.revenue),
                    amountStyle: SalesText.strong,
                    pillGap: 8,
                    pill: SalesPill(
                      label: '#${i + 1} Best',
                      color: SalesColors.rankPill,
                      style: SalesText.pill,
                      radius: 13,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
