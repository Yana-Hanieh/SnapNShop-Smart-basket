import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/data/sample_products.dart';
import 'package:snapnshop/models/product.dart';
import 'package:snapnshop/screens/product_management/product_csv.dart';

class _FakeShare extends SharePlatform {
  ShareParams? params;

  @override
  Future<ShareResult> share(ShareParams params) async {
    this.params = params;
    return const ShareResult('', ShareResultStatus.success);
  }
}

void main() {
  test('Writes a heading and one line per product', () {
    final lines = productsToCsv(sampleProducts).split('\r\n');
    expect(
      lines.first,
      'SKU,Name,Category,Price (USD),Status,Quantity,Recognition accuracy (%)',
    );
    expect(
      lines[1],
      'PST-101,Organic Bananas,Fresh Produce,2.49,In Stock,324,99.4',
    );
    expect(lines.length, 6); // heading, four products, final line break
  });

  test('Quotes commas and quotes', () {
    const product = Product(
      sku: 'A1',
      name: 'Rice, 5" bag',
      category: 'Pantry',
      price: 1,
      status: StockStatus.inStock,
      quantity: 1,
      accuracy: 90,
      icon: '',
      tileColor: AppColors.sage,
    );
    expect(productsToCsv([product]), contains('A1,"Rice, 5"" bag",Pantry,'));
  });

  test('Shares the file as products.csv', () async {
    final share = _FakeShare();
    final original = SharePlatform.instance;
    SharePlatform.instance = share;
    addTearDown(() => SharePlatform.instance = original);

    await shareProductsCsv(sampleProducts, const Rect.fromLTWH(1, 2, 3, 4));
    expect(share.params!.fileNameOverrides, ['products.csv']);
    final file = share.params!.files!.single;
    expect(file.mimeType, 'text/csv');
    final bytes = await file.readAsBytes();
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(utf8.decode(bytes), endsWith(productsToCsv(sampleProducts)));
  });
}
