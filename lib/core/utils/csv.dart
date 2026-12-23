import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

/// Writes [rows] as CSV text.
String toCsv(List<List<String>> rows) =>
    rows.map((row) => '${row.map(_cell).join(',')}\r\n').join();

/// Quotes a value that holds a comma, a quote or a line break.
String _cell(String value) => value.contains(RegExp('[",\r\n]'))
    ? '"${value.replaceAll('"', '""')}"'
    : value;

/// Opens the share sheet with [csv] as [fileName]. Browsers that cannot share
/// files download it instead. [origin] is where iPads attach the share sheet.
Future<void> shareCsv(String csv, String fileName, Rect origin) async {
  // The byte order mark makes Excel read accents and Arabic text correctly.
  final bytes = Uint8List.fromList(utf8.encode('\u{FEFF}$csv'));
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'text/csv')],
      fileNameOverrides: [fileName],
      sharePositionOrigin: origin,
    ),
  );
}
