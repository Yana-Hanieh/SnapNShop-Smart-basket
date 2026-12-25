import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_theme.dart';
import 'package:snapnshop/data/sample_preferences.dart';
import 'package:snapnshop/models/shopping_profile.dart';
import 'package:snapnshop/screens/preferences/preferences_screen.dart';

void main() {
  late ShoppingProfile saved;
  var storageFails = false;

  Future<void> pumpScreen(WidgetTester tester) async {
    // Tall enough to show the whole page.
    await tester.binding.setSurfaceSize(const Size(402, 1900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: PreferencesScreen(
          options: samplePreferenceOptions,
          profile: sampleShoppingProfile,
          onSave: (profile) async {
            if (storageFails) throw Exception('disk full');
            saved = profile;
          },
        ),
      ),
    );
  }

  /// Scrolls to [target] first, as the page is longer than the test screen.
  Future<void> tapOn(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tapOn(tester, find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Preferences saved'), findsOneWidget);
  }

  testWidgets('Chips switch on and off', (tester) async {
    await pumpScreen(tester);
    for (final chip in ['Peanuts', 'Soy', 'MSG', 'Vegan', 'Oatly']) {
      await tapOn(tester, find.text(chip));
    }
    await save(tester);
    expect(saved.avoided, {'Gluten', 'Artificial Food Dyes', 'Soy', 'MSG'});
    expect(saved.diet, {...sampleShoppingProfile.diet, 'Vegan'});
    expect(saved.brands, {...sampleShoppingProfile.brands, 'Oatly'});
  });

  testWidgets('Typed entries become chips, without duplicates', (tester) async {
    await pumpScreen(tester);
    final allergy = find.byType(TextField).first;
    final brand = find.byType(TextField).last;

    await tester.enterText(allergy, '  Mustard ');
    await tapOn(tester, find.text('Add').first);
    await tester.enterText(allergy, 'mustard');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    // Already offered, so it is only selected.
    await tester.enterText(allergy, 'sesame');
    await tapOn(tester, find.text('Add').first);
    // Nothing to add.
    await tester.enterText(allergy, '   ');
    await tapOn(tester, find.text('Add').first);
    await tester.enterText(brand, "Trader Joe's");
    await tapOn(tester, find.text('Add').last);
    await tester.pump();

    expect(find.text('Mustard'), findsOneWidget);
    await save(tester);
    expect(saved.avoided, {
      ...sampleShoppingProfile.avoided,
      'Mustard',
      'Sesame',
    });
    expect(saved.brands, {...sampleShoppingProfile.brands, "Trader Joe's"});

    // A deselected entry stays listed.
    await tapOn(tester, find.text('Mustard'));
    await save(tester);
    expect(saved.avoided, isNot(contains('Mustard')));
    expect(find.text('Mustard'), findsOneWidget);
  });

  testWidgets('Budget follows the quick picks and the slider', (tester) async {
    await pumpScreen(tester);
    String shown() =>
        tester.widget<Text>(find.byKey(const ValueKey('budget-value'))).data!;
    expect(shown(), r'$50');

    await tapOn(tester, find.text(r'$120'));
    await tester.pumpAndSettle();
    expect(shown(), r'$120');

    final slider = find.byType(Slider).first;
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    await tester.drag(slider, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(shown(), r'$200');
    await tester.drag(slider, const Offset(-800, 0));
    await tester.pumpAndSettle();
    expect(shown(), r'$15');
    await save(tester);
    expect(saved.tripBudget, 15);
  });

  testWidgets('Savings threshold needs the suggestions', (tester) async {
    await pumpScreen(tester);
    final toggles = find.byType(AnimatedAlign);
    await tapOn(tester, find.text('25%'));
    await tester.pumpAndSettle();
    expect(find.text('Save ≥ 25%'), findsOneWidget);
    expect(
      find.text('Only suggest swaps saving 25% or more', findRichText: true),
      findsOneWidget,
    );

    await tapOn(tester, toggles.first);
    await tapOn(tester, toggles.last);
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('5%'));
    await save(tester);
    expect(saved.suggestCheaper, isFalse);
    expect(saved.budgetAlert, isFalse);
    expect(saved.minSavingsPercent, 25);
  });

  testWidgets('Two changes at once both count', (tester) async {
    await pumpScreen(tester);
    final toggles = find.byType(AnimatedAlign);
    await tester.ensureVisible(toggles.first);
    await tester.pumpAndSettle();
    await tester.tap(toggles.first);
    await tester.tap(toggles.last);
    await save(tester);
    expect(saved.suggestCheaper, isFalse);
    expect(saved.budgetAlert, isFalse);
  });

  testWidgets('Says so when saving fails', (tester) async {
    storageFails = true;
    addTearDown(() => storageFails = false);
    await pumpScreen(tester);
    await tapOn(tester, find.text('Save'));
    expect(find.text('Could not save the preferences'), findsOneWidget);
    expect(find.text('Preferences saved'), findsNothing);
  });

  testWidgets('Fits a small phone with large text', (tester) async {
    await pumpScreen(tester);
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
