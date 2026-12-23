import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/product.dart';
import 'package:snapnshop/models/product_stats.dart';

import 'product_csv.dart';
import 'product_management_format.dart';
import 'product_management_style.dart';
import 'widgets/product_card.dart';
import 'widgets/product_search_bar.dart';
import 'widgets/product_stats_section.dart';
import 'widgets/stock_filter_bar.dart';

/// Product management screen: summary cards, search, stock filters and the
/// product list. Searching and the stock filters work on [products] directly.
class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({
    super.key,
    required this.stats,
    required this.products,
    this.updatedLabel = 'Updated just now',
    this.onFilter,
    this.exportProducts = shareProductsCsv,
    this.onEditProduct,
  });

  final ProductStats stats;
  final List<Product> products;
  final String updatedLabel;

  /// Called when the dark filter button next to the search field is tapped.
  final VoidCallback? onFilter;

  /// Exports the products in the list, given the export button's place on the
  /// screen. Shares them as a CSV file unless replaced, for example in tests.
  final Future<void> Function(List<Product> products, Rect origin)
  exportProducts;
  final ValueChanged<Product>? onEditProduct;

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  String _query = '';
  StockStatus? _status;

  List<Product> get _visibleProducts {
    final query = _query.trim().toLowerCase();
    return [
      for (final p in widget.products)
        if ((_status == null || p.status == _status) &&
            (p.name.toLowerCase().contains(query) ||
                p.sku.toLowerCase().contains(query)))
          p,
    ];
  }

  Future<void> _export(Rect origin) async {
    // Read now, not at the last redraw, so a filter just tapped counts.
    final products = _visibleProducts;
    if (products.isEmpty) return;
    try {
      await widget.exportProducts(products, origin);
    } catch (error) {
      debugPrint('Product export failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not export the products')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ProductColors.page,
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 14),
                        ProductStatsSection(stats: widget.stats),
                        ProductSearchBar(
                          onChanged: (text) => setState(() => _query = text),
                          onFilter: widget.onFilter,
                        ),
                        StockFilterBar(
                          selected: _status,
                          onSelected: (s) => setState(() => _status = s),
                          onExport: products.isEmpty ? null : _export,
                        ),
                        _ListHeading(
                          count: products.length,
                          updatedLabel: widget.updatedLabel,
                        ),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      0,
                      14,
                      12 + MediaQuery.paddingOf(context).bottom,
                    ),
                    sliver: products.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Text(
                                'No products found',
                                textAlign: TextAlign.center,
                                style: ProductText.search,
                              ),
                            ),
                          )
                        : SliverList.separated(
                            itemCount: products.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) => ProductCard(
                              product: products[i],
                              onEdit: widget.onEditProduct == null
                                  ? null
                                  : () => widget.onEditProduct!(products[i]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "4 products" on the left and the last update on the right.
class _ListHeading extends StatelessWidget {
  const _ListHeading({required this.count, required this.updatedLabel});

  final int count;
  final String updatedLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 9),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Text(
            counted(count, 'product', 'products'),
            style: ProductText.listHeading,
          ),
          Text(updatedLabel, style: ProductText.listHeading),
        ],
      ),
    );
  }
}
