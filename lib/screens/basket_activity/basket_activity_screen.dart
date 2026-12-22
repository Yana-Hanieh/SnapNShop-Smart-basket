import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/models/basket_activity.dart';

import 'activity_csv.dart';
import 'basket_activity_style.dart';
import 'widgets/activity_header.dart';
import 'widgets/events_card.dart';
import 'widgets/network_summary_card.dart';

/// Basket activity screen: the latest events of the smart baskets, which can
/// be filtered and exported, and a summary of the whole network.
class BasketActivityScreen extends StatefulWidget {
  const BasketActivityScreen({
    super.key,
    required this.events,
    required this.summary,
    this.exportEvents = shareActivityCsv,
    this.onNotifications,
    this.onRefresh,
  });

  /// Newest first.
  final List<BasketEvent> events;
  final NetworkSummary summary;

  /// Exports the events in the list, given the export button's place on the
  /// screen. Shares them as a CSV file unless replaced, for example in tests.
  final Future<void> Function(List<BasketEvent> events, Rect origin)
  exportEvents;
  final VoidCallback? onNotifications;

  /// Called when "Refresh network" is tapped.
  final VoidCallback? onRefresh;

  @override
  State<BasketActivityScreen> createState() => _BasketActivityScreenState();
}

class _BasketActivityScreenState extends State<BasketActivityScreen> {
  /// Null means "All activity".
  ActivityKind? _kind;

  List<BasketEvent> get _visibleEvents => [
    for (final e in widget.events)
      if (_kind == null || e.kind == _kind) e,
  ];

  Future<void> _export(Rect origin) async {
    // Read now, not at the last redraw, so a filter just chosen counts.
    final events = _visibleEvents;
    if (events.isEmpty) return;
    try {
      await widget.exportEvents(events, origin);
    } catch (error) {
      debugPrint('Activity export failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not export the activity')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = _visibleEvents;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ActivityColors.page,
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                children: [
                  ActivityHeader(
                    onExport: events.isEmpty ? null : _export,
                    onNotifications: widget.onNotifications,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        10,
                        59,
                        10,
                        30 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          EventsCard(
                            events: events,
                            selected: _kind,
                            onSelected: (kind) => setState(() => _kind = kind),
                          ),
                          const SizedBox(height: 14),
                          NetworkSummaryCard(
                            summary: widget.summary,
                            onRefresh: widget.onRefresh,
                          ),
                        ],
                      ),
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
