import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/shopping_profile.dart';

import 'preferences_style.dart';
import 'widgets/add_entry_field.dart';
import 'widgets/budget_card.dart';
import 'widgets/chip_group.dart';
import 'widgets/preference_card.dart';

/// Preferences screen: the shopper's allergies, diet, budget and brands.
/// Changes show at once and are handed to [onSave] with the Save button.
class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({
    super.key,
    required this.options,
    required this.profile,
    required this.onSave,
  });

  final PreferenceOptions options;

  /// The profile to start from.
  final ShoppingProfile profile;

  /// Stores the profile. The screen reports an error when this throws.
  final Future<void> Function(ShoppingProfile profile) onSave;

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late ShoppingProfile _profile = widget.profile;

  /// Entries typed in on this screen or in the given profile. They stay
  /// listed when deselected, so a slip is easily undone.
  late final List<String> _customAvoided = [
    ...widget.profile.avoided.difference({
      ...widget.options.allergens,
      ...widget.options.sensitivities,
    }),
  ];
  late final List<String> _customBrands = [
    ...widget.profile.brands.difference({...widget.options.brands}),
  ];

  void _update(ShoppingProfile profile) => setState(() => _profile = profile);

  static Set<String> _toggled(Set<String> set, String entry) =>
      set.contains(entry) ? set.difference({entry}) : {...set, entry};

  void _toggleAvoided(String entry) =>
      _update(_profile.copyWith(avoided: _toggled(_profile.avoided, entry)));

  void _toggleDiet(String entry) =>
      _update(_profile.copyWith(diet: _toggled(_profile.diet, entry)));

  void _toggleBrand(String entry) =>
      _update(_profile.copyWith(brands: _toggled(_profile.brands, entry)));

  /// The chip for [entry], ignoring case. Without one, adds it to [custom].
  static String _chipFor(
    String entry,
    List<String> offered,
    List<String> custom,
  ) {
    // Phone keyboards type a curly or a straight apostrophe.
    String plain(String text) => text.toLowerCase().replaceAll('’', "'");
    for (final option in [...offered, ...custom]) {
      if (plain(option) == plain(entry)) return option;
    }
    custom.add(entry);
    return entry;
  }

  void _addAvoided(String entry) {
    final options = widget.options;
    final chip = _chipFor(entry, [
      ...options.allergens,
      ...options.sensitivities,
    ], _customAvoided);
    _update(_profile.copyWith(avoided: {..._profile.avoided, chip}));
  }

  void _addBrand(String entry) {
    final chip = _chipFor(entry, widget.options.brands, _customBrands);
    _update(_profile.copyWith(brands: {..._profile.brands, chip}));
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    var message = 'Preferences saved';
    try {
      await widget.onSave(_profile);
    } catch (error) {
      debugPrint('Saving the shopping profile failed: $error');
      message = 'Could not save the preferences';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: PreferencesColors.page,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(12, 28, 12, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 660),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    _Header(onSave: _save),
                    _allergies(),
                    _diet(),
                    BudgetCard(
                      profile: _profile,
                      onChanged: (change) => _update(change(_profile)),
                      brands: _brands(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _allergies() {
    return PreferenceCard(
      icon: 'assets/icons/pref_alert.svg',
      color: PreferencesColors.alert,
      title: 'Allergies & Intolerances',
      subtitle: 'Instant yellow alert when scanned items match',
      children: [
        ChipGroup(
          label: 'Major allergens (peanuts, tree nuts, shellfish...)',
          options: widget.options.allergens,
          selected: _profile.avoided,
          color: PreferencesColors.alert,
          onToggled: _toggleAvoided,
        ),
        const PreferenceDivider(),
        ChipGroup(
          label: 'Ingredient sensitivities (dyes, preservatives...)',
          options: [...widget.options.sensitivities, ..._customAvoided],
          selected: _profile.avoided,
          color: PreferencesColors.alert,
          icon: 'assets/icons/pref_x.svg',
          onToggled: _toggleAvoided,
        ),
        AddEntryField(
          hint: 'Add allergen or sensitivity (e.g., Sesame)',
          color: PreferencesColors.alert,
          onAdded: _addAvoided,
        ),
      ],
    );
  }

  Widget _diet() {
    ChipGroup group(String label, List<String> options) => ChipGroup(
      label: label,
      options: options,
      selected: _profile.diet,
      color: PreferencesColors.diet,
      onToggled: _toggleDiet,
    );
    return PreferenceCard(
      icon: 'assets/icons/leaf.svg',
      color: PreferencesColors.diet,
      title: 'Dietary Lifestyle & Religious Rules',
      subtitle: 'Filters compliant products & safe swaps',
      children: [
        group('Religious & ingredient rules', widget.options.dietRules),
        const PreferenceDivider(),
        group('Plant-based preferences', widget.options.plantBased),
        const PreferenceDivider(),
        group('Health & diet-related', widget.options.health),
      ],
    );
  }

  List<Widget> _brands() => [
    ChipGroup(
      label: 'Specific brand preferences',
      note: 'Prioritize trusted or store-value brands',
      options: [...widget.options.brands, ..._customBrands],
      selected: _profile.brands,
      color: PreferencesColors.brand,
      onToggled: _toggleBrand,
    ),
    AddEntryField(
      hint: "Add preferred brand (e.g., Trader Joe's)...",
      color: PreferencesColors.brand,
      onAdded: _addBrand,
    ),
  ];
}

/// "My Shopping Profile" with the Save button.
class _Header extends StatelessWidget {
  const _Header({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text('My Shopping Profile', style: PreferencesText.title),
                Text(
                  'Powers live basket alerts & smart swaps',
                  style: PreferencesText.body,
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            child: Material(
              color: PreferencesColors.diet,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onSave,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/pref_check.svg',
                        width: 14,
                        height: 14,
                      ),
                      Text('Save', style: PreferencesText.control),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
