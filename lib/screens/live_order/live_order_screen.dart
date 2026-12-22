
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/core/widgets/app_bottom_nav.dart';
import 'package:snapnshop/core/widgets/app_card.dart';
import 'package:snapnshop/core/widgets/buttons.dart';
import 'package:snapnshop/core/widgets/product_thumb.dart';
import 'package:snapnshop/models/order.dart';

class CartProduct {
  CartProduct({
    required this.name,
    required this.unitPrice,
    required this.kind,
    this.quantity = 2,
  });

  final String name;
  final double unitPrice;
  final ProductKind kind;
  int quantity;

  double get total => unitPrice * quantity;
}

class LiveCartScreen extends StatefulWidget {
  const LiveCartScreen({
    super.key,
    this.onCheckout,
    this.onNavigationTap,
  });

  final VoidCallback? onCheckout;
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
    ),
    CartProduct(
      name: 'Oat Milk',
      unitPrice: 35,
      kind: ProductKind.milk,
    ),
    CartProduct(
      name: 'Bread',
      unitPrice: 45,
      kind: ProductKind.bread,
    ),
    CartProduct(
      name: 'Avocados',
      unitPrice: 55,
      kind: ProductKind.leaf,
    ),
  ];

  String _searchQuery = '';

  double get _total =>
      _products.fold(0, (sum, product) => sum + product.total);

  bool get _isOverBudget => _total > budget;

  List<CartProduct> get _filteredProducts {
    return _products
        .where(
          (product) =>
              product.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildSearchField(),
              const SizedBox(height: 20),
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
                onPressed: _products.isEmpty ? null : widget.onCheckout,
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
              color: AppColors.charcoal,
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            setState(() {
              _searchQuery = '';
              _searchController.clear();
            });
          },
          icon: const Icon(Icons.tune_rounded),
          color: AppColors.charcoal,
          tooltip: 'Clear search',
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
            style: TextStyle(fontSize: 13, color: AppColors.muted),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Total Live Basket',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
          Text(
            '₺${_total.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _isOverBudget
                  ? const Color(0xFFB94C43)
                  : AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}
