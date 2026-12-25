import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/product.dart';

import '../product_management_format.dart';
import '../product_management_style.dart';
import 'icon_tile_button.dart';

/// One product: tile, name, price, stock and recognition accuracy.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onEdit});

  final Product product;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final accuracy = product.accuracy?.toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ProductColors.card,
        borderRadius: BorderRadius.circular(23),
        boxShadow: const [
          BoxShadow(
            color: ProductColors.productShadow,
            offset: Offset(0, 7),
            blurRadius: 25,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: product.tileColor,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: SvgPicture.asset(product.icon),
              ),
              const SizedBox(width: 13),
              Expanded(child: _Details(product: product)),
              const SizedBox(width: 13),
              IconTileButton(
                tooltip: 'Edit ${product.name}',
                icon: 'assets/icons/edit.svg',
                color: ProductColors.editButton,
                size: const Size.square(36),
                radius: 12,
                onPressed: onEdit,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(
            height: 0.635,
            thickness: 0.635,
            color: ProductColors.divider,
          ),
          const SizedBox(height: 14),
          // A Wrap, so the accuracy moves down when large text needs the room.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _StockPill(status: product.status, quantity: product.quantity),
              // The design draws the line just above the middle.
              if (accuracy != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: SvgPicture.asset('assets/icons/accuracy_line.svg'),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 31),
                child: Text(
                  accuracy == null ? 'New' : '$accuracy%',
                  semanticsLabel: accuracy == null
                      ? 'New, recognition accuracy not measured yet'
                      : 'Recognition accuracy $accuracy%',
                  style: ProductText.accuracy,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: product.sku,
              children: [
                TextSpan(
                  text: ' · ${product.category}',
                  style: ProductText.category,
                ),
              ],
            ),
            style: ProductText.sku,
          ),
          const SizedBox(height: 4),
          Text(product.name, style: ProductText.name),
          const SizedBox(height: 3),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: ProductText.price,
          ),
        ],
      ),
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({required this.status, required this.quantity});

  final StockStatus status;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final (background, dot) = switch (status) {
      StockStatus.inStock => (AppColors.sage, ProductColors.inStockDot),
      StockStatus.lowStock => (
        ProductColors.lowStockPill,
        ProductColors.lowStockDot,
      ),
      StockStatus.outOfStock => (
        ProductColors.outOfStockPill,
        ProductColors.outOfStockDot,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(status.label, style: ProductText.stock)),
          const SizedBox(width: 6),
          Text('(${grouped(quantity)})', style: ProductText.quantity),
        ],
      ),
    );
  }
}
