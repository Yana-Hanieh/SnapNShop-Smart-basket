import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

import 'package:snapnshop/models/product.dart';

/// Writes [products] as CSV text, with a heading row first.
String productsToCsv(List<Product> products) {
  final rows = [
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
        p.accuracy.toStringAsFixed(1),
      ],
  ];
  return rows.map((row) => '${row.map(_cell).join(',')}\r\n').join();
}

/// Quotes a value that holds a comma, a quote or a line break.
String _cell(String value) => value.contains(RegExp('[",\r\n]'))
    ? '"${value.replaceAll('"', '""')}"'
    : value;

/// Opens the share sheet with products.csv. Browsers that cannot share files
/// download it instead. [origin] is where iPads attach the share sheet.
Future<void> shareProductsCsv(List<Product> products, Rect origin) async {
  // The byte order mark makes Excel read accents and Arabic text correctly.
  final bytes = Uint8List.fromList(
    utf8.encode('\u{FEFF}${productsToCsv(products)}'),
  );
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'text/csv')],
      fileNameOverrides: ['products.csv'],
      sharePositionOrigin: origin,
    ),
  );
}
