import 'package:flutter_test/flutter_test.dart';

import 'package:snapnshop/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const SnapNShopApp());
    expect(find.text('4 products'), findsOneWidget);
  });
}
