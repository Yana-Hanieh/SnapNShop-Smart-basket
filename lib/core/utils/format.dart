/// Small helpers to show money and dates the same way on every screen.
library;

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// 1248.3 → "₺1,248.30". Negative values use a real minus sign: "−₺12.00".
String lira(double value) {
  final text = value.abs().toStringAsFixed(2);
  final parts = text.split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${value < 0 ? '−' : ''}₺$whole.${parts[1]}';
}

/// Like [lira] but drops ".00" for whole amounts: 49.0 → "₺49".
String liraShort(double value) {
  final full = lira(value);
  return full.endsWith('.00') ? full.substring(0, full.length - 3) : full;
}

String _two(int n) => n.toString().padLeft(2, '0');
String _short(int month) => _months[month - 1].substring(0, 3);

/// "12:14"
String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// "12 Dec · 12:14"
String formatDayTime(DateTime d) => '${d.day} ${_short(d.month)} · ${formatTime(d)}';

/// "12 Dec 2026, 12:14"
String formatDateTime(DateTime d) => '${d.day} ${_short(d.month)} ${d.year}, ${formatTime(d)}';

/// "Sat, 12 Dec 2026 · 12:14"
String formatLongDateTime(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${_short(d.month)} ${d.year} · ${formatTime(d)}';

/// "December 2026"
String formatMonthYear(DateTime d) => '${_months[d.month - 1]} ${d.year}';
