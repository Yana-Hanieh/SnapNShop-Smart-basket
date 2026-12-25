import 'dart:ui';

import 'package:snapnshop/core/utils/csv.dart';
import 'package:snapnshop/models/product.dart';

/// Writes [products] as CSV text, with a heading row first.
String productsToCsv(List<Product> products) => toCsv([
  [
    'SKU',
    'Name',
    'Category',
    'Price (USD)',
    'Status',
    'Quantity',
    'Recognition accuracy (%)',
  ],
  for (final p in products)
    [
      p.sku,
      p.name,
      p.category,
      p.price.toStringAsFixed(2),
      p.status.label,
      '${p.quantity}',
      p.accuracy?.toStringAsFixed(1) ?? '',
    ],
]);

/// Shares [products] as products.csv.
Future<void> shareProductsCsv(List<Product> products, Rect origin) =>
    shareCsv(productsToCsv(products), 'products.csv', origin);
