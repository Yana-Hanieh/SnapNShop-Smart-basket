/// Writes 24862 as "24,862".
String grouped(int number) => number.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

/// Writes a count with the right word, for example "1 product", "4 products".
String counted(int count, String one, String many) =>
    '${grouped(count)} ${count == 1 ? one : many}';
