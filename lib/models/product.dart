import 'dart:ui';

enum StockStatus {
  inStock('In Stock'),
  lowStock('Low Stock'),
  outOfStock('Out of Stock');

  const StockStatus(this.label);

  /// Products with this many items or fewer count as low on stock.
  static const lowStockLimit = 50;

  factory StockStatus.forQuantity(int quantity) => switch (quantity) {
    <= 0 => outOfStock,
    <= lowStockLimit => lowStock,
    _ => inStock,
  };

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
    this.accuracy,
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

  /// Recognition accuracy in percent, for example 99.4. Null until the
  /// baskets have recognised the product.
  final double? accuracy;

  /// SVG asset shown on the tile, and the tile's colour.
  final String icon;
  final Color tileColor;
}
