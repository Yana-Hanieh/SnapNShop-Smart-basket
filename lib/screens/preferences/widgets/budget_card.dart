import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/shopping_profile.dart';

import '../preferences_style.dart';
import 'preference_card.dart';
import 'preference_controls.dart';

String _dollars(int value) => '\$$value';
String _percent(int value) => '$value%';

/// "Budget Sensitivity" card: trip budget, savings and, in [brands], the
/// preferred brands.
class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.profile,
    required this.onChanged,
    required this.brands,
  });

  final ShoppingProfile profile;

  /// Called with the change to make, rather than a changed [profile], so that
  /// two changes before the next redraw both count.
  final ValueChanged<ShoppingProfile Function(ShoppingProfile)> onChanged;
  final List<Widget> brands;

  @override
  Widget build(BuildContext context) {
    return PreferenceCard(
      icon: 'assets/icons/wallet.svg',
      color: PreferencesColors.brand,
      title: 'Budget Sensitivity',
      subtitle: 'Target trip budget, savings threshold & brands',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: PreferencesColors.budgetValue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          _dollars(profile.tripBudget),
          key: const ValueKey('budget-value'),
          style: PreferencesText.value,
        ),
      ),
      children: [
        _tripBudget(),
        const PreferenceDivider(),
        SwitchRow(
          title: 'Suggest Cheaper Alternatives',
          subtitle: TextSpan(
            children: [
              const TextSpan(text: 'Only suggest swaps saving '),
              TextSpan(
                text: _percent(profile.minSavingsPercent),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: PreferencesColors.ink,
                ),
              ),
              const TextSpan(text: ' or more'),
            ],
          ),
          value: profile.suggestCheaper,
          onChanged: (on) => onChanged((p) => p.copyWith(suggestCheaper: on)),
        ),
        // The threshold means nothing while no swaps are suggested.
        ExcludeFocus(
          excluding: !profile.suggestCheaper,
          child: IgnorePointer(
            ignoring: !profile.suggestCheaper,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: profile.suggestCheaper ? 1 : 0.45,
              child: _savingsThreshold(),
            ),
          ),
        ),
        SwitchRow(
          title: 'Alert at 80% of trip budget',
          subtitle: const TextSpan(text: 'Warn before exceeding target spend'),
          value: profile.budgetAlert,
          onChanged: (on) => onChanged((p) => p.copyWith(budgetAlert: on)),
        ),
        const PreferenceDivider(),
        ...brands,
      ],
    );
  }

  Widget _tripBudget() {
    void select(int value) => onChanged((p) => p.copyWith(tripBudget: value));
    const label = 'Target Budget per Shopping Trip';
    const min = ShoppingProfile.minTripBudget;
    const max = ShoppingProfile.maxTripBudget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(child: Text(label, style: PreferencesText.label)),
            Text(
              '${_dollars(min)} – ${_dollars(max)}',
              style: PreferencesText.label,
            ),
          ],
        ),
        PreferenceSlider(
          label: label,
          value: profile.tripBudget,
          min: min,
          max: max,
          step: 5,
          format: _dollars,
          onChanged: select,
        ),
        QuickPicks(
          values: const [30, 50, 80, 120],
          selected: profile.tripBudget,
          format: _dollars,
          onSelected: select,
          height: 36,
          color: PreferencesColors.chip,
          selectedColor: PreferencesColors.brand,
          style: PreferencesText.control,
          selectedStyle: PreferencesText.control,
        ),
      ],
    );
  }

  Widget _savingsThreshold() {
    void select(int value) =>
        onChanged((p) => p.copyWith(minSavingsPercent: value));
    const label = 'Minimum Savings Threshold';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PreferencesColors.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PreferencesColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A Wrap, so the badge moves down when large text needs the room.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(label, style: PreferencesText.label),
              DecoratedBox(
                decoration: const ShapeDecoration(
                  color: PreferencesColors.diet,
                  shape: StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  child: Text(
                    'Save ≥ ${_percent(profile.minSavingsPercent)}',
                    style: PreferencesText.control,
                  ),
                ),
              ),
            ],
          ),
          PreferenceSlider(
            label: label,
            value: profile.minSavingsPercent,
            min: ShoppingProfile.minSavings,
            max: ShoppingProfile.maxSavings,
            format: _percent,
            onChanged: select,
          ),
          QuickPicks(
            values: const [5, 10, 15, 25],
            selected: profile.minSavingsPercent,
            format: _percent,
            onSelected: select,
            height: 30,
            color: PreferencesColors.card,
            selectedColor: PreferencesColors.diet,
            style: PreferencesText.label,
            selectedStyle: PreferencesText.chip,
          ),
        ],
      ),
    );
  }
}
