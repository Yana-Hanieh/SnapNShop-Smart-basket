import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/basket_activity.dart';

import '../../basket_settings/basket_settings_style.dart' show hairline;
import '../basket_activity_style.dart';
import 'activity_card.dart';

/// "Smart basket activity" card: heading, filter and the list of events.
class EventsCard extends StatelessWidget {
  const EventsCard({
    super.key,
    required this.events,
    required this.selected,
    required this.onSelected,
  });

  /// The events to show, already filtered.
  final List<BasketEvent> events;

  /// Null means "All activity".
  final ActivityKind? selected;
  final ValueChanged<ActivityKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 94),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: bottomLine(ActivityColors.headerDivider),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Smart basket activity', style: ActivityText.heading),
                    const SizedBox(height: 6),
                    Text(
                      'Live operational events from connected devices',
                      style: ActivityText.note,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _FilterButton(selected: selected, onSelected: onSelected),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (events.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    'No activity found',
                    textAlign: TextAlign.center,
                    style: ActivityText.note,
                  ),
                ),
              for (final (i, event) in events.indexed)
                _EventRow(event: event, showDivider: i < events.length - 1),
            ],
          ),
        ),
      ],
    );
  }
}

/// Opens a menu to choose which kind of event is listed.
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.selected, required this.onSelected});

  final ActivityKind? selected;
  final ValueChanged<ActivityKind?> onSelected;

  static String _label(ActivityKind? kind) => kind?.label ?? 'All activity';

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ActivityColors.filter,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: AppColors.lavender, width: hairline),
      ),
      clipBehavior: Clip.antiAlias,
      // The menu ignores null values, so each item reports its own tap.
      child: PopupMenuButton<void>(
        tooltip: 'Filter basket activity',
        position: PopupMenuPosition.under,
        clipBehavior: Clip.antiAlias,
        color: ActivityColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        itemBuilder: (_) => [
          for (final kind in [null, ...ActivityKind.values])
            PopupMenuItem(
              onTap: () => onSelected(kind),
              child: Text(
                _label(kind),
                style: kind == selected
                    ? ActivityText.event
                    : ActivityText.filter,
              ),
            ),
        ],
        child: Container(
          width: 144,
          constraints: const BoxConstraints(minHeight: 45),
          padding: const EdgeInsets.fromLTRB(11.6, 4, 15.6, 4),
          child: Row(
            children: [
              SvgPicture.asset('assets/icons/activity_filter.svg'),
              const SizedBox(width: 12),
              Expanded(
                child: Text(_label(selected), style: ActivityText.filter),
              ),
              const SizedBox(width: 4),
              SvgPicture.asset('assets/icons/chevron_down.svg'),
            ],
          ),
        ),
      ),
    );
  }
}

/// One event: coloured icon, what happened and when.
class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.showDivider});

  final BasketEvent event;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (event.kind) {
      ActivityKind.success => (AppColors.pistachio, 'check'),
      ActivityKind.attention => (AppColors.butter, 'activity_warning'),
      ActivityKind.update => (AppColors.lavender, 'activity_focus'),
    };
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: showDivider ? bottomLine() : null,
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(11),
              ),
              child: SvgPicture.asset('assets/icons/$icon.svg'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: ActivityText.event),
                  const SizedBox(height: 5),
                  Text(event.details, style: ActivityText.details),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(event.timeLabel, style: ActivityText.time),
          ],
        ),
      ),
    );
  }
}
