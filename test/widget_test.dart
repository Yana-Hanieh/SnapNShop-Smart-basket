import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:snapnshop/main.dart';

/// Loads the real Inter font, so text in tests is measured like on a phone.
Future<void> loadInter() async {
  final loader = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(loadInter);

  testWidgets('App opens on the Payment screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const SnapNShopApp());
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('PAYMENT METHOD'), findsOneWidget);
  });
}
