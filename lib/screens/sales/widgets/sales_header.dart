import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';

import '../sales_style.dart';

/// "Sales Overview" title with the period button and the notifications bell.
class SalesHeader extends StatelessWidget {
  const SalesHeader({
    super.key,
    required this.periods,
    required this.selected,
    required this.onSelected,
    this.onNotifications,
  });

  final List<String> periods;

  /// Index in [periods].
  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback? onNotifications;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      // The bell sits 8px further in than the title, as in the design.
      padding: const EdgeInsets.fromLTRB(12, 9, 20, 7),
      alignment: Alignment.center,
      // A Wrap, so the buttons move down when large text needs the room.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 9),
                  child: Text('Today', style: SalesText.caption),
                ),
                const SizedBox(height: 2),
                Text('Sales Overview', style: SalesText.title),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: _PeriodButton(
                    periods: periods,
                    selected: selected,
                    onSelected: onSelected,
                  ),
                ),
                const SizedBox(width: 8),
                _BellButton(onPressed: onNotifications),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({
    required this.periods,
    required this.selected,
    required this.onSelected,
  });

  final List<String> periods;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: SalesColors.buttonShadow,
            offset: Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: Material(
        color: SalesColors.card,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: PopupMenuButton<int>(
          tooltip: 'Choose period',
          initialValue: selected,
          onSelected: onSelected,
          position: PopupMenuPosition.under,
          clipBehavior: Clip.antiAlias,
          color: SalesColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          itemBuilder: (_) => [
            for (final (i, period) in periods.indexed)
              PopupMenuItem(
                value: i,
                child: Text(period, style: SalesText.label),
              ),
          ],
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset('assets/icons/calendar.svg'),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(periods[selected], style: SalesText.label),
                ),
                const SizedBox(width: 8),
                RotatedBox(
                  quarterTurns: 1,
                  child: SvgPicture.asset('assets/icons/chevron.svg'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Notifications',
      child: SizedBox.square(
        dimension: 40,
        child: Material(
          color: SalesColors.card,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Stack(
              children: [
                Center(child: SvgPicture.asset('assets/icons/bell_dark.svg')),
                Positioned(
                  left: 25,
                  top: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.lavender,
                      shape: BoxShape.circle,
                      border: Border.all(color: SalesColors.card, width: 1.27),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
