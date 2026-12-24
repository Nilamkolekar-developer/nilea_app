class OrderItem {
  const OrderItem({
    required this.name,
    required this.price,
    required this.quantity,
    required this.size,
  });

  final String name;
  final int price;
  final int quantity;
  final String size;

  String get title => size.isEmpty
      ? '$name × $quantity'
      : '$name (size $size) × $quantity';

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        name: json['name'] as String,
        price: json['price'] as int,
        quantity: json['quantity'] as int,
        size: json['size'] as String? ?? '',
      );
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.location,
    required this.note,
    required this.isOnline,
    required this.isPaid,
    required this.paymentUrl,
    required this.paymentId,
    required this.items,
    required this.delivery,
    required this.coupon,
    required this.discount,
    required this.platformFee,
    required this.total,
    required this.status,
    required this.created,
    required this.courier,
    required this.tracking,
    required this.trackingUrl,
    required this.reason,
    required this.isRefunded,
    required this.expected,
    required this.delayNote,
    required this.pickup,
    required this.isLate,
    required this.rider,
  });

  static const _statuses = [
    'New',
    'Packed',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  /// Online order that is not paid yet, so it is not confirmed. The server
  /// changes it to "New" after the payment.
  static const unpaid = 'Unpaid';

  final int id;
  final String name;
  final String phone;
  final String address;
  /// "latitude,longitude", or empty if the address was typed.
  final String location;
  final String note;

  /// Online payment, otherwise cash on delivery.
  final bool isOnline;
  final bool isPaid;

  /// Page where the customer can pay, or empty.
  final String paymentUrl;

  /// Number of the payment at Razorpay, or empty.
  final String paymentId;
  final List<OrderItem> items;
  final int delivery;

  /// Code that was used, or empty, and the rupees it took off.
  final String coupon;
  final int discount;
  final int platformFee;
  final int total;
  final String status;
  final DateTime created;

  // Who took the packet. Empty until it is shipped.
  final String courier;
  final String tracking;
  final String trackingUrl;

  /// Why the customer cancelled or returns it.
  final String reason;
  final bool isRefunded;

  /// Delivery date the customer sees. Null while the order is not paid.
  final DateTime? expected;
  final String delayNote;

  /// When a return is collected.
  final DateTime? pickup;

  /// The delivery or the pickup should have been before today.
  final bool isLate;

  /// Account of the delivery person, or 0.
  final int rider;

  static const pickupPlanned = 'Pickup planned';

  static const _returnStatuses = [
    'Return requested',
    pickupPlanned,
    'Picked up',
    'Returned',
    'Return declined',
  ];

  bool get _isReturn => _returnStatuses.contains(status);

  /// What the admin can choose for this order now.
  List<String> get choices => _isReturn
      ? _returnStatuses
      : [
          // Not paid, or a status that is no longer used.
          if (!_statuses.contains(status)) status,
          ..._statuses,
          if (status == 'Delivered') 'Returned',
        ];

  bool get needsAdmin =>
      status == 'New' || status == 'Return requested' || isLate;

  /// Still on the way to the customer, so the date can change.
  bool get isOpen =>
      const ['New', 'Confirmed', 'Packed', 'Shipped'].contains(status);

  /// The customer gets money back. A delivered cash order was paid too.
  bool get needsRefund =>
      status == 'Returned' || (status == 'Cancelled' && isPaid);

  String get mapLink => 'https://www.google.com/maps?q=$location';

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as int,
        name: json['name'] as String,
        phone: json['phone'] as String,
        address: json['address'] as String,
        location: json['location'] as String? ?? '',
        note: json['note'] as String,
        isOnline: json['payment'] == 'online',
        isPaid: json['paid'] == 1,
        paymentUrl: json['payment_url'] as String? ?? '',
        paymentId: json['payment_id'] as String? ?? '',
        items: [
          for (final item in json['items'] as List)
            OrderItem.fromJson(item as Map<String, dynamic>),
        ],
        delivery: json['delivery'] as int? ?? 0,
        coupon: json['coupon'] as String? ?? '',
        discount: json['discount'] as int? ?? 0,
        platformFee: json['platform_fee'] as int? ?? 0,
        total: json['total'] as int,
        status: json['status'] as String,
        created: DateTime.parse(json['created'] as String).toLocal(),
        courier: json['courier'] as String? ?? '',
        tracking: json['tracking'] as String? ?? '',
        trackingUrl: json['tracking_url'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        isRefunded: json['refunded'] == 1,
        expected: DateTime.tryParse(json['expected'] as String? ?? ''),
        delayNote: json['delay_note'] as String? ?? '',
        pickup: DateTime.tryParse(json['pickup'] as String? ?? '')?.toLocal(),
        isLate: json['isLate'] as bool? ?? false,
        rider: json['rider'] as int? ?? 0,
      );
}