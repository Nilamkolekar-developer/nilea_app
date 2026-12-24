import 'package:jewellery_app/models/order_model.dart';

/// What a customer may see of an order. It has no name or address.
class TrackedOrder {
  const TrackedOrder({
    required this.id,
    required this.status,
    required this.created,
    required this.times,
    required this.courier,
    required this.tracking,
    required this.trackingUrl,
    required this.items,
    required this.delivery,
    required this.coupon,
    required this.discount,
    required this.platformFee,
    required this.total,
    required this.isOnline,
    required this.isPaid,
    required this.isRefunded,
    required this.returnUntil,
    required this.expected,
    required this.firstExpected,
    required this.delayNote,
    required this.pickup,
    required this.isLate,
    required this.key,
    required this.canCancel,
    required this.canReturn,
  });

  final int id;
  final String status;
  final DateTime created;

  /// Status -> when the order got it.
  final Map<String, DateTime> times;
  final String courier;
  final String tracking;
  final String trackingUrl;
  final List<OrderItem> items;
  final int delivery;

  /// Code that was used, or empty, and the rupees it took off.
  final String coupon;
  final int discount;
  final int platformFee;
  final int total;
  final bool isOnline;
  final bool isPaid;
  final bool isRefunded;

  /// Last moment to ask for a return, or null before the delivery.
  final DateTime? returnUntil;

  /// Delivery date now, and the one the customer saw first.
  final DateTime? expected;
  final DateTime? firstExpected;

  /// Why it is later.
  final String delayNote;

  /// When a return is collected.
  final DateTime? pickup;

  /// The delivery or the pickup should have been before today.
  final bool isLate;

  /// Proves that this customer placed the order. Only on the My Orders page;
  /// otherwise it is empty and the next two are false.
  final String key;
  final bool canCancel;
  final bool canReturn;

  bool get isCancelled => status == 'Cancelled';

  bool get isUnpaid => status == OrderModel.unpaid;

  /// Asked for a return that was not declined.
  bool get isReturn => returnSteps.containsKey(status);

  /// Delivered, or in a return after that.
  bool get isWithCustomer =>
      status == 'Delivered' || status == 'Return declined' || isReturn;

  /// The admin chose a later date than the first one.
  bool get isMovedLater {
    final now = expected;
    final first = firstExpected;
    return now != null && first != null && now.isAfter(first);
  }

  /// Status -> what the customer reads.
  static const steps = {
    'New': 'Confirmed',
    'Packed': 'Packed',
    'Shipped': 'Shipped',
    'Delivered': 'Delivered',
  };

  static const returnSteps = {
    'Return requested': 'Return asked',
    OrderModel.pickupPlanned: 'Pickup planned',
    'Picked up': 'Picked up',
    'Returned': 'Returned to us',
  };

  factory TrackedOrder.fromJson(Map<String, dynamic> json) {
    DateTime time(Object? value) => DateTime.parse(value as String).toLocal();

    return TrackedOrder(
      id: json['id'] as int,
      status: json['status'] as String,
      created: time(json['created']),
      times: {
        for (final entry in (json['times'] as Map<String, dynamic>).entries)
          entry.key: time(entry.value),
      },
      courier: json['courier'] as String,
      tracking: json['tracking'] as String,
      trackingUrl: json['tracking_url'] as String,
      items: [
        for (final item in json['items'] as List)
          OrderItem.fromJson(item as Map<String, dynamic>),
      ],
      delivery: json['delivery'] as int,
      coupon: json['coupon'] as String? ?? '',
      discount: json['discount'] as int? ?? 0,
      platformFee: json['platform_fee'] as int? ?? 0,
      total: json['total'] as int,
      isOnline: json['payment'] == 'online',
      isPaid: json['paid'] == 1,
      isRefunded: json['refunded'] == 1,
      returnUntil:
          json['returnUntil'] == null ? null : time(json['returnUntil']),
      expected: DateTime.tryParse(json['expected'] as String? ?? ''),
      firstExpected:
          DateTime.tryParse(json['first_expected'] as String? ?? ''),
      delayNote: json['delay_note'] as String? ?? '',
      pickup: DateTime.tryParse(json['pickup'] as String? ?? '')?.toLocal(),
      isLate: json['isLate'] as bool? ?? false,
      key: json['key'] as String? ?? '',
      canCancel: json['canCancel'] as bool? ?? false,
      canReturn: json['canReturn'] as bool? ?? false,
    );
  }
}