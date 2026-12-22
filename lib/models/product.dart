import 'dart:ui';

enum StockStatus {
  inStock('In Stock'),
  lowStock('Low Stock'),
  outOfStock('Out of Stock');

  const StockStatus(this.label);

  final String label;
}

/// A product the smart baskets can recognise.
class Product {
  const Product({
    required this.sku,
    required this.name,
    required this.category,
    required this.price,
    required this.status,
    required this.quantity,
    required this.accuracy,
    required this.icon,
    required this.tileColor,
  });

  final String sku;
  final String name;
  final String category;

  /// In dollars.
  final double price;

  final StockStatus status;
  final int quantity;

  /// Recognition accuracy in percent, for example 99.4.
  final double accuracy;

  /// SVG asset shown on the tile, and the tile's colour.
  final String icon;
  final Color tileColor;
}
