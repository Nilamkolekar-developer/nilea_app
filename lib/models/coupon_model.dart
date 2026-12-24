import 'package:intl/intl.dart';
import 'package:jewellery_app/utils/price_format.dart';

/// A coupon the admin made. The server checks it again for every order.
class CouponModel {
  const CouponModel({
    required this.code,
    required this.isPercent,
    required this.value,
    required this.minTotal,
    required this.maxDiscount,
    required this.ends,
    required this.once,
    required this.shown,
    this.hasEnded = false,
    this.note = '',
  });

  final String code;

  /// [value] is percent, otherwise rupees.
  final bool isPercent;
  final int value;

  /// Smallest price of the pieces. 0 is no limit.
  final int minTotal;

  /// Largest discount in rupees. 0 is no limit.
  final int maxDiscount;

  /// The last day, or null if it never ends.
  final DateTime? ends;

  /// Only one order for each phone number.
  final bool once;

  /// Every customer sees it in the bag.
  final bool shown;
  final bool hasEnded;

  /// Why the customer gets it, such as "For your first order".
  final String note;

  bool isEnoughFor(int itemsTotal) => itemsTotal > 0 && itemsTotal >= minTotal;

  /// Must be the same as on the server.
  int discountFor(int itemsTotal) {
    if (!isEnoughFor(itemsTotal)) return 0;
    if (!isPercent) return value;
    final discount = itemsTotal * value ~/ 100;
    return maxDiscount > 0 && discount > maxDiscount ? maxDiscount : discount;
  }

  /// "10% off, up to ₹100"
  String get title {
    if (!isPercent) return '${formatPrice(value)} off';
    return maxDiscount > 0
        ? '$value% off, up to ${formatPrice(maxDiscount)}'
        : '$value% off';
  }

  /// "On orders of ₹500 or more · Until 31 Dec", or empty.
  String get rules => [
        if (note.isNotEmpty) note,
        if (minTotal > 0) 'On orders of ${formatPrice(minTotal)} or more',
        if (once) 'One time for each customer',
        if (ends != null) 'Until ${DateFormat('d MMM').format(ends!)}',
      ].join(' · ');

  factory CouponModel.fromJson(Map<String, dynamic> json) => CouponModel(
        code: json['code'] as String,
        isPercent: json['isPercent'] as bool,
        value: json['value'] as int,
        minTotal: json['minTotal'] as int,
        maxDiscount: json['maxDiscount'] as int,
        ends: DateTime.tryParse(json['ends'] as String),
        once: json['once'] as bool,
        shown: json['shown'] as bool,
        hasEnded: json['hasEnded'] as bool? ?? false,
        note: json['note'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'isPercent': isPercent,
        'value': value,
        'minTotal': minTotal,
        'maxDiscount': maxDiscount,
        'ends': ends == null ? null : DateFormat('yyyy-MM-dd').format(ends!),
        'once': once,
        'shown': shown,
      };
}