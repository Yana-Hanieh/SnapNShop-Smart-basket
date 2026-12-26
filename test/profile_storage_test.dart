import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:snapnshop/data/profile_storage.dart';
import 'package:snapnshop/main.dart';
import 'package:snapnshop/models/shopping_profile.dart';

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  test('A saved profile is read back in full', () async {
    expect(await loadShoppingProfile(), isNull);
    const profile = ShoppingProfile(
      avoided: {'Soy', 'Mustard'},
      diet: {'Vegan'},
      brands: {"Trader Joe's"},
      tripBudget: 85,
      suggestCheaper: false,
      minSavingsPercent: 17,
      budgetAlert: false,
    );
    await saveShoppingProfile(profile);
    final loaded = await loadShoppingProfile();
    expect(loaded!.toJson(), profile.toJson());
  });

  test('A damaged profile is ignored', () async {
    for (final text in ['{oops', '[]', '{"avoided": 3}']) {
      await SharedPreferencesAsync().setString('shopping_profile', text);
      expect(await loadShoppingProfile(), isNull);
    }
  });

  test('Amounts outside the sliders are brought back in', () {
    final profile = ShoppingProfile.fromJson({
      'tripBudget': 900,
      'minSavingsPercent': 0,
    });
    expect(profile.tripBudget, ShoppingProfile.maxTripBudget);
    expect(profile.minSavingsPercent, ShoppingProfile.minSavings);
  });

  testWidgets('Saved preferences survive a restart', (tester) async {
    Future<void> openPreferences() async {
      await tester.pumpWidget(const SnapNShopApp());
      await tester.pumpAndSettle();
      // Select the retailer interface first.
      await tester.ensureVisible(find.text('Store Dashboard'));
      await tester.tap(find.text('Store Dashboard'));
      await tester.pumpAndSettle();
      // Open Preferences from the retailer navigation.
      await tester.tap(find.text('Preferences'));
      await tester.pumpAndSettle();
    }

    await openPreferences();
    await tester.enterText(find.byType(TextField).first, 'Mustard');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Preferences saved'), findsOneWidget);

    // Removes the app, so nothing is left but what is on the device.
    await tester.pumpWidget(const SizedBox());
    await openPreferences();
    expect(find.text('Mustard'), findsOneWidget);
  });
}
