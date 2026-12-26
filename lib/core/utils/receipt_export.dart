import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'package:snapnshop/core/utils/format.dart';
import 'package:snapnshop/models/order.dart';

/// Plain-text receipt, for sharing in a message.
String receiptText(Order order) {
  final lines = <String>[
    'SnapNShop receipt #${order.receiptNo}',
    '${order.store} · ${formatDateTime(order.date)}',
    'Basket ${order.basketLabel} · ${order.itemCount} items',
    '',
    for (final item in order.items) '${item.quantity} × ${item.name}  ${lira(item.lineTotal)}',
    if (order.items.isNotEmpty) '',
    'Subtotal  ${lira(order.subtotal)}',
    if (order.promoCode != null) 'Promo ${order.promoCode}  ${lira(-order.promoDiscount)}',
    if (order.vat != null) 'VAT included  ${lira(order.vat!)}',
    'Total paid  ${lira(order.total)}',
    if (order.paidWith.isNotEmpty) 'Paid with ${order.paidWith}',
  ];
  return lines.join('\n');
}

/// Opens the share sheet with the receipt as text.
Future<void> shareReceiptText(Order order, Rect origin) => SharePlus.instance.share(
  ShareParams(text: receiptText(order), subject: 'SnapNShop receipt', sharePositionOrigin: origin),
);

/// Builds a one-page PDF receipt.
Future<Uint8List> buildReceiptPdf(Order order) async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Inter-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Inter-Bold.ttf'));
  const charcoal = PdfColor.fromInt(0xFF34372C);
  const muted = PdfColor.fromInt(0xFF7A7D70);

  pw.Widget row(String left, String right, {bool strong = false}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          left,
          style: pw.TextStyle(font: strong ? bold : regular, fontSize: strong ? 13 : 11),
        ),
        pw.Text(
          right,
          style: pw.TextStyle(font: strong ? bold : regular, fontSize: strong ? 13 : 11),
        ),
      ],
    ),
  );

  final doc = pw.Document(title: 'SnapNShop receipt #${order.receiptNo}');
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a5,
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
      build: (_) => pw.DefaultTextStyle(
        style: pw.TextStyle(color: charcoal, font: regular),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('SnapNShop', style: pw.TextStyle(font: bold, fontSize: 20)),
            pw.SizedBox(height: 4),
            pw.Text('Receipt #${order.receiptNo}', style: const pw.TextStyle(color: muted)),
            pw.Text('${order.store} · ${formatDateTime(order.date)}', style: const pw.TextStyle(color: muted)),
            pw.Text('Basket ${order.basketLabel} · ${order.itemCount} items', style: const pw.TextStyle(color: muted)),
            pw.Divider(color: muted),
            for (final item in order.items) row('${item.quantity} × ${item.name}', lira(item.lineTotal)),
            if (order.items.isNotEmpty) pw.Divider(color: muted),
            row('Subtotal', lira(order.subtotal)),
            if (order.promoCode != null) row('Promo · ${order.promoCode}', lira(-order.promoDiscount)),
            if (order.vat != null) row('VAT included', lira(order.vat!)),
            row('Total paid', lira(order.total), strong: true),
            if (order.paidWith.isNotEmpty) row('Paid with', order.paidWith),
            pw.SizedBox(height: 16),
            pw.Text('Thank you for shopping with SnapNShop!', style: const pw.TextStyle(color: muted)),
          ],
        ),
      ),
    ),
  );
  return doc.save();
}

/// Makes the PDF receipt and opens the share sheet, where it can be saved.
Future<void> shareReceiptPdf(Order order, Rect origin) async {
  final bytes = await buildReceiptPdf(order);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
      fileNameOverrides: ['SnapNShop-receipt-${order.receiptNo}.pdf'],
      sharePositionOrigin: origin,
    ),
  );
}

/// Where the share sheet attaches on iPads: the widget that was tapped.
Rect shareOrigin(BuildContext context) {
  final box = context.findRenderObject();
  if (box is RenderBox && box.hasSize) return box.localToGlobal(Offset.zero) & box.size;
  return const Rect.fromLTWH(0, 0, 1, 1);
}
