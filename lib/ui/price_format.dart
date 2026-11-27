/// Position before every group of three digits, counted from the right.
final _thousands = RegExp(r'\B(?=(\d{3})+$)');

/// 1500000 → "1.500.000 đ".
String formatPrice(int price) => '${'$price'.replaceAll(_thousands, '.')} đ';
