import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/product.dart';
import 'package:snapnshop/models/product_stats.dart';

import 'product_csv.dart';
import 'product_management_format.dart';
import 'product_management_style.dart';
import 'widgets/product_card.dart';
import 'widgets/product_header.dart';
import 'widgets/product_search_bar.dart';
import 'widgets/product_sheet.dart';
import 'widgets/product_stats_section.dart';
import 'widgets/stock_filter_bar.dart';

/// Product management screen: title with the add button, summary cards, search,
/// stock filters and the product list. Searching and the stock filters work on
/// [products] directly. Added and edited products are kept until
/// the app closes.
class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({
    super.key,
    required this.stats,
    required this.products,
    required this.categories,
    this.updatedLabel = 'Updated just now',
    this.onFilter,
    this.exportProducts = shareProductsCsv,
  });

  final ProductStats stats;
  final List<Product> products;

  /// Offered when adding or editing a product.
  final List<String> categories;
  final String updatedLabel;

  /// Called when the dark filter button next to the search field is tapped.
  /// Without it, the button opens a category filter.
  final VoidCallback? onFilter;

  /// Exports the products in the list, given the export button's place on the
  /// screen. Shares them as a CSV file unless replaced, for example in tests.
  final Future<void> Function(List<Product> products, Rect origin)
  exportProducts;

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  String _query = '';
  StockStatus? _status;

  /// Only products of this category are shown. Null shows every category.
  String? _category;

  /// The given products with the changes made on this screen, newest first.
  late List<Product> _products = [...widget.products];

  @override
  void didUpdateWidget(ProductManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.products, widget.products)) {
      _products = [...widget.products];
    }
  }

  /// The given figures, corrected for the changes made on this screen.
  ProductStats get _stats {
    int low(List<Product> products) =>
        products.where((p) => p.status != StockStatus.inStock).length;
    final stats = widget.stats;
    return stats.copyWith(
      totalProducts:
          stats.totalProducts + _products.length - widget.products.length,
      lowStockItems:
          stats.lowStockItems + low(_products) - low(widget.products),
    );
  }

  List<Product> get _visibleProducts {
    final query = _query.trim().toLowerCase();
    return [
      for (final p in _products)
        if ((_status == null || p.status == _status) &&
            (_category == null || p.category == _category) &&
            (p.name.toLowerCase().contains(query) ||
                p.sku.toLowerCase().contains(query)))
          p,
    ];
  }

  /// Opens the sheet for a new product, or to edit [product].
  Future<Product?> _openSheet([Product? product]) => showProductSheet(
    context,
    categories: widget.categories,
    usedSkus: {
      for (final p in _products)
        if (p != product) p.sku.toUpperCase(),
    },
    product: product,
  );

  Future<void> _addProduct() async {
    final added = await _openSheet();
    if (added == null || !mounted) return;
    setState(() => _products.insert(0, added));
    _showMessage('${added.name} added');
  }

  Future<void> _editProduct(Product product) async {
    final edited = await _openSheet(product);
    if (edited == null || !mounted) return;
    final index = _products.indexOf(product);
    if (index < 0) return;
    setState(() => _products[index] = edited);
    _showMessage('${edited.name} updated');
  }

  /// Lets the manager show one category only.
  Future<void> _chooseCategory() async {
    final categories = {...widget.categories, for (final p in _products) p.category}.toList()..sort();
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Filter by category', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            for (final c in ['All categories', ...categories])
              ListTile(
                title: Text(c),
                trailing: (c == (_category ?? 'All categories')) ? const Icon(Icons.check_rounded) : null,
                onTap: () => Navigator.pop(context, c),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _category = picked == 'All categories' ? null : picked);
  }

  void _showMessage(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _export(Rect origin) async {
    // Read now, not at the last redraw, so a filter just tapped counts.
    final products = _visibleProducts;
    if (products.isEmpty) return;
    try {
      await widget.exportProducts(products, origin);
    } catch (error) {
      debugPrint('Product export failed: $error');
      if (!mounted) return;
      _showMessage('Could not export the products');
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
                        ProductHeader(onAddProduct: _addProduct),
                        ProductStatsSection(stats: _stats),
                        ProductSearchBar(
                          onChanged: (text) => setState(() => _query = text),
                          onFilter: widget.onFilter ?? _chooseCategory,
                        ),
                        if (_category != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: InputChip(
                                label: Text(_category!),
                                onDeleted: () => setState(() => _category = null),
                              ),
                            ),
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
                              onEdit: () => _editProduct(products[i]),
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
