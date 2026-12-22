import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:snapnshop/core/theme/app_colors.dart';
import 'package:snapnshop/models/basket_activity.dart';

import '../../basket_settings/basket_settings_style.dart' show hairline;
import '../../product_management/product_management_format.dart';
import '../basket_activity_style.dart';
import 'activity_card.dart';

/// "Network summary" card: figures about all baskets and the refresh button.
class NetworkSummaryCard extends StatelessWidget {
  const NetworkSummaryCard({super.key, required this.summary, this.onRefresh});

  final NetworkSummary summary;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final session = summary.averageSession;
    return ActivityCard(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      children: [
        Text('Network summary', style: ActivityText.heading),
        const SizedBox(height: 18),
        _SummaryRow(
          label: 'Online devices',
          value: '${summary.onlineDevices} / ${summary.totalDevices}',
        ),
        _SummaryRow(label: 'Events today', value: grouped(summary.eventsToday)),
        _SummaryRow(
          label: 'Needs attention',
          value: '${summary.needsAttention}',
          color: summary.needsAttention > 0 ? ActivityColors.attention : null,
        ),
        _SummaryRow(
          label: 'Avg. session',
          value: '${session.inMinutes}m ${session.inSeconds % 60}s',
        ),
        const SizedBox(height: 18),
        _RefreshButton(onPressed: onRefresh),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.color});

  final String label;
  final String value;

  /// Colour of [value], when it should stand out.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 53),
        decoration: bottomLine(),
        child: Row(
          children: [
            Expanded(child: Text(label, style: ActivityText.summaryLabel)),
            const SizedBox(width: 12),
            Text(
              value,
              style: ActivityText.summaryValue.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  const _RefreshButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.sage,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(
            color: ActivityColors.refreshBorder,
            width: hairline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 45),
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset('assets/icons/activity_refresh.svg'),
                const SizedBox(width: 9),
                Flexible(
                  child: Text('Refresh network', style: ActivityText.button),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
