import 'package:intl/intl.dart';

/// $54,252.00  |  $0.2840  |  $0.00002700
String formatPrice(double? v) {
  if (v == null) return '--';
  final abs = v.abs();
  int digits;
  if (abs >= 1) {
    digits = 2;
  } else if (abs >= 0.01) {
    digits = 4;
  } else if (abs >= 0.0001) {
    digits = 6;
  } else {
    digits = 8;
  }
  return NumberFormat.currency(symbol: '\$', decimalDigits: digits).format(v);
}

/// $1.92T, $45.00B, $3.20M
String formatCompactUsd(double? v) {
  if (v == null) return '--';
  return NumberFormat.compactCurrency(symbol: '\$', decimalDigits: 2).format(v);
}

/// 19.8M, 120.4M (for coin supply)
String formatCompactNumber(double? v) {
  if (v == null) return '--';
  return NumberFormat.compact().format(v);
}

/// +1.23%  |  -0.45%
String formatPercent(double? v) {
  if (v == null) return '--';
  final sign = v > 0 ? '+' : '';
  return '$sign${v.toStringAsFixed(2)}%';
}
