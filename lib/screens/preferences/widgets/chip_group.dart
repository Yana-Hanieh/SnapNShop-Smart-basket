import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../preferences_style.dart';

/// A small heading with chips below it, any number of which can be selected.
class ChipGroup extends StatelessWidget {
  const ChipGroup({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.color,
    required this.onToggled,
    this.note,
    this.icon = 'assets/icons/pref_alert.svg',
  });

  final String label;

  /// Explains the group, below the label.
  final String? note;
  final List<String> options;
  final Set<String> selected;

  /// Fill of the selected chips.
  final Color color;

  /// Icon of the selected chips.
  final String icon;
  final ValueChanged<String> onToggled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: PreferencesText.section),
        if (note case final note?) ...[
          const SizedBox(height: 2),
          Text(note, style: PreferencesText.small),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              _Chip(
                key: ValueKey(option),
                label: option,
                selected: selected.contains(option),
                color: color,
                icon: icon,
                onPressed: () => onToggled(option),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.color,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final Color color;
  final String icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            // Outside, so selecting a chip does not move the others.
            side: selected
                ? const BorderSide(
                    color: PreferencesColors.selectedBorder,
                    width: 2,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  )
                : BorderSide.none,
          ),
        ),
        child: Material(
          color: selected ? color : PreferencesColors.chip,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    SvgPicture.asset(icon, width: 12, height: 12),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: selected
                          ? PreferencesText.chip
                          : PreferencesText.label,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
