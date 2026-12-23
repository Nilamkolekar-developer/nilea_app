import 'package:intl/intl.dart';

final _format = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

/// 84500 -> ₹84,500
String formatPrice(int price) => _format.format(price);