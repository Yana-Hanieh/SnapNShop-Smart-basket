import 'package:material_ui/material_ui.dart';

import '../preferences_style.dart';

/// Slider over whole numbers, with the design's thumb and one-colour track.
class PreferenceSlider extends StatelessWidget {
  const PreferenceSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.step = 1,
  });

  /// Read out by screen readers.
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final String Function(int value) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: SizedBox(
        // Taller than the 22px thumb, to be easier to grab.
        height: 42,
        child: SliderTheme(
          data: SliderThemeData(
            trackHeight: 8,
            trackShape: const _TrackShape(),
            thumbShape: const _ThumbShape(),
            tickMarkShape: SliderTickMarkShape.noTickMark,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            overlayColor: PreferencesColors.control.withValues(alpha: 0.12),
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            padding: EdgeInsets.zero,
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: (max - min) ~/ step,
            semanticFormatterCallback: (v) => format(v.round()),
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ),
    );
  }
}

const _thumbRadius = 11.0;

class _TrackShape extends SliderTrackShape {
  const _TrackShape();

  /// Where the thumb's centre can go. The track is painted [_thumbRadius]
  /// wider on both sides, so the thumb never leaves it.
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final height = sliderTheme.trackHeight!;
    return Rect.fromLTWH(
      offset.dx + _thumbRadius,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width - 2 * _thumbRadius,
      height,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    context.canvas.drawRRect(
      RRect.fromLTRBR(
        rect.left - _thumbRadius,
        rect.top,
        rect.right + _thumbRadius,
        rect.bottom,
        const Radius.circular(4),
      ),
      Paint()..color = PreferencesColors.diet,
    );
  }
}

class _ThumbShape extends SliderComponentShape {
  const _ThumbShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_thumbRadius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas
      ..drawCircle(
        center + const Offset(0, 1),
        _thumbRadius,
        Paint()
          ..color = PreferencesColors.thumbShadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawCircle(
        center,
        _thumbRadius,
        Paint()..color = PreferencesColors.card,
      )
      ..drawCircle(center, 8, Paint()..color = PreferencesColors.control);
  }
}

/// Row of equally wide buttons that set a common value.
class QuickPicks extends StatelessWidget {
  const QuickPicks({
    super.key,
    required this.values,
    required this.selected,
    required this.format,
    required this.onSelected,
    required this.height,
    required this.color,
    required this.selectedColor,
    required this.style,
    required this.selectedStyle,
  });

  final List<int> values;

  /// Not necessarily one of [values].
  final int selected;
  final String Function(int value) format;
  final ValueChanged<int> onSelected;
  final double height;
  final Color color;
  final Color selectedColor;
  final TextStyle style;
  final TextStyle selectedStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        for (final value in values)
          Expanded(
            child: Semantics(
              button: true,
              selected: value == selected,
              child: Material(
                color: value == selected ? selectedColor : color,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelected(value),
                  child: Container(
                    height: height,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        format(value),
                        style: value == selected ? selectedStyle : style,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Title and explanation with a switch on the right.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final InlineSpan subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: PreferencesText.control),
                Text.rich(subtitle, style: PreferencesText.small),
              ],
            ),
          ),
          _Toggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 200);
    return Semantics(
      toggled: value,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => onChanged(!value),
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: duration,
            width: 48,
            height: 28,
            padding: const EdgeInsets.all(2),
            decoration: ShapeDecoration(
              color: value
                  ? PreferencesColors.control
                  : PreferencesColors.switchOff,
              shape: const StadiumBorder(),
            ),
            child: AnimatedAlign(
              duration: duration,
              curve: Curves.easeOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: const SizedBox.square(
                dimension: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: PreferencesColors.card,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
