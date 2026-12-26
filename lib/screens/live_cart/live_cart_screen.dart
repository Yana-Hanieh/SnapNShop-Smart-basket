import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/app_bottom_nav.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/buttons.dart';
import 'package:snapnshop/core/widgets/product_thumb.dart';
import 'package:snapnshop/models/order.dart';

enum CartFilter {
  all,
  dairy,
  bakery,
  produce,
  pantry,
}

class CartProduct {
  CartProduct({
    required this.name,
    required this.unitPrice,
    required this.kind,
    required this.category,
    this.quantity = 2,
  });

  final String name;
  final double unitPrice;
  final ProductKind kind;
  final ItemCategory category;
  int quantity;

  double get total => unitPrice * quantity;
}

class LiveCartScreen extends StatefulWidget {
  const LiveCartScreen({
    super.key,
    this.onCheckout,
    this.onNavigationTap,
  });

  /// Called with everything in the cart when Checkout is tapped.
  final ValueChanged<List<OrderItem>>? onCheckout;
  final ValueChanged<int>? onNavigationTap;

  @override
  State<LiveCartScreen> createState() => _LiveCartScreenState();
}

class _LiveCartScreenState extends State<LiveCartScreen> {
  static const double budget = 650;

  final TextEditingController _searchController = TextEditingController();

  final List<CartProduct> _products = [
    CartProduct(
      name: 'Organic Bananas',
      unitPrice: 40,
      kind: ProductKind.apple,
      category: ItemCategory.produce,
    ),
    CartProduct(
      name: 'Oat Milk',
      unitPrice: 35,
      kind: ProductKind.milk,
      category: ItemCategory.dairy,
    ),
    CartProduct(
      name: 'Bread',
      unitPrice: 45,
      kind: ProductKind.bread,
      category: ItemCategory.bakery,
    ),
    CartProduct(
      name: 'Avocados',
      unitPrice: 55,
      kind: ProductKind.leaf,
      category: ItemCategory.produce,
    ),
  ];

  String _searchQuery = '';
  CartFilter _selectedFilter = CartFilter.all;

  double get _total =>
      _products.fold(0, (sum, product) => sum + product.total);

  bool get _isOverBudget => _total > budget;

  List<CartProduct> get _filteredProducts {
    return _products.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      final matchesCategory = switch (_selectedFilter) {
        CartFilter.all => true,
        CartFilter.dairy =>
          product.category == ItemCategory.dairy,
        CartFilter.bakery =>
          product.category == ItemCategory.bakery,
        CartFilter.produce =>
          product.category == ItemCategory.produce,
        CartFilter.pantry =>
          product.category == ItemCategory.pantry,
      };

      return matchesSearch && matchesCategory;
    }).toList();
  }

  String get _filterLabel {
    return switch (_selectedFilter) {
      CartFilter.all => 'All categories',
      CartFilter.dairy => 'Dairy & eggs',
      CartFilter.bakery => 'Bakery',
      CartFilter.produce => 'Fruit & veg',
      CartFilter.pantry => 'Pantry',
    };
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateQuantity(CartProduct product, int change) {
    setState(() {
      product.quantity += change;

      if (product.quantity <= 0) {
        _products.remove(product);
      }
    });
  }

  void _checkout() {
    widget.onCheckout!([
      for (final p in _products)
        OrderItem(
          name: p.name,
          quantity: p.quantity,
          unitPrice: p.unitPrice,
          kind: p.kind,
          category: p.category,
        ),
    ]);
  }

  void _selectFilter(CartFilter filter) {
    setState(() {
      _selectedFilter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 14),
              _buildSearchField(),
              const SizedBox(height: 16),
              if (_selectedFilter != CartFilter.all)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Showing: $_filterLabel',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _selectFilter(CartFilter.all),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _products.isEmpty
                    ? _buildEmptyState()
                    : _buildProductList(),
              ),
              if (_isOverBudget && _products.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildBudgetWarning(),
              ],
              const SizedBox(height: 12),
              _buildTotal(),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Checkout',
                onPressed: _products.isEmpty || widget.onCheckout == null ? null : _checkout,
                icon: Icons.shopping_bag_outlined,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: widget.onNavigationTap ?? (_) {},
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Live Cart',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _buildFilterButton(),
      ],
    );
  }

  Widget _buildFilterButton() {
    return PopupMenuButton<CartFilter>(
      tooltip: 'Filter products',
      initialValue: _selectedFilter,
      onSelected: _selectFilter,
      color: AppColors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      itemBuilder: (context) => [
        _filterMenuItem(CartFilter.all, 'All categories'),
        _filterMenuItem(CartFilter.dairy, 'Dairy & eggs'),
        _filterMenuItem(CartFilter.bakery, 'Bakery'),
        _filterMenuItem(CartFilter.produce, 'Fruit & veg'),
        _filterMenuItem(CartFilter.pantry, 'Pantry'),
      ],
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: const Icon(
          Icons.tune_rounded,
          size: 20,
          color: AppColors.charcoal,
        ),
      ),
    );
  }

  PopupMenuItem<CartFilter> _filterMenuItem(
    CartFilter filter,
    String label,
  ) {
    return PopupMenuItem<CartFilter>(
      value: filter,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (_selectedFilter == filter)
            const Icon(
              Icons.check_rounded,
              size: 18,
              color: AppColors.darkGreen,
            ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search an item in the cart',
        hintStyle: const TextStyle(
          color: AppColors.placeholder,
          fontSize: 14,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.muted,
        ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.pistachio),
        ),
      ),
    );
  }

  Widget _buildProductList() {
    final products = _filteredProducts;

    if (products.isEmpty) {
      return const Center(
        child: Text(
          'No matching items found',
          style: TextStyle(color: AppColors.muted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = products[index];

        return AppCard(
          radius: 16,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          child: Row(
            children: [
              ProductThumb(product.kind, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '₺${product.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _updateQuantity(product, -1),
                      child: const Icon(Icons.remove, size: 15),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      'x${product.quantity}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 9),
                    InkWell(
                      onTap: () => _updateQuantity(product, 1),
                      child: const Icon(Icons.add, size: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_basket_outlined,
            size: 65,
            color: AppColors.pistachio,
          ),
          SizedBox(height: 16),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Add items to track your total live',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetWarning() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF9E5E1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEBC4BC)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFB94C43),
            size: 25,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Over Budget by ₺${(_total - budget).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB94C43),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'You’ve exceeded your ₺${budget.toStringAsFixed(2)} budget. Remove items to stay on track.',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

 Widget _buildTotal() {
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Total Live Basket',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '₺${_total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _isOverBudget
                      ? const Color(0xFFB94C43)
                      : AppColors.charcoal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
