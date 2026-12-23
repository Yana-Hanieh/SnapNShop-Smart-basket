import 'dart:ui';

import 'package:snapnshop/core/utils/csv.dart';
import 'package:snapnshop/models/basket_activity.dart';

/// Writes [events] as CSV text, with a heading row first.
String activityToCsv(List<BasketEvent> events) => toCsv([
  ['Event', 'Details', 'Type', 'Time'],
  for (final e in events) [e.title, e.details, e.kind.label, e.timeLabel],
]);

/// Shares [events] as basket_activity.csv.
Future<void> shareActivityCsv(List<BasketEvent> events, Rect origin) =>
    shareCsv(activityToCsv(events), 'basket_activity.csv', origin);
