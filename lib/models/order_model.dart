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
    required this.items,
    required this.delivery,
    required this.total,
    required this.status,
    required this.created,
  });

  static const statuses = ['New', 'Confirmed', 'Delivered', 'Cancelled'];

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
  final List<OrderItem> items;
  final int delivery;
  final int total;
  final String status;
  final DateTime created;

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
        items: [
          for (final item in json['items'] as List)
            OrderItem.fromJson(item as Map<String, dynamic>),
        ],
        delivery: json['delivery'] as int? ?? 0,
        total: json['total'] as int,
        status: json['status'] as String,
        created: DateTime.parse(json['created'] as String).toLocal(),
      );
}