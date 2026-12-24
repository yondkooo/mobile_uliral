/// 1234567 → «1,234,567₮». Жин бүртгээгүй бол үнэ null.
String formatPrice(int? price) {
  if (price == null) return 'Үнэ бодогдоогүй';
  final digits = price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
  return '$digits₮';
}

String formatWeight(double? kg) {
  if (kg == null) return 'Жинлээгүй';
  return '${kg.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '')} кг';
}

String formatDateTime(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}.${two(d.month)}.${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
}
