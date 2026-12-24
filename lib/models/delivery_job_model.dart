import 'package:jewellery_app/models/order_model.dart';

/// An order that a delivery person brings or collects.
class DeliveryJob {
  const DeliveryJob({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.location,
    required this.note,
    required this.items,
    required this.total,
    required this.isOnline,
    required this.isPaid,
    required this.status,
    required this.expected,
    required this.pickup,
    required this.isLate,
  });

  final int id;
  final String name;
  final String phone;
  final String address;

  /// "latitude,longitude", or empty.
  final String location;
  final String note;
  final List<OrderItem> items;
  final int total;
  final bool isOnline;
  final bool isPaid;
  final String status;
  final DateTime? expected;
  final DateTime? pickup;
  final bool isLate;

  /// Collects a return, otherwise brings an order.
  bool get isPickup => status == OrderModel.pickupPlanned;

  /// The customer pays this in cash now.
  bool get takesCash => !isPickup && !isOnline && !isPaid;

  factory DeliveryJob.fromJson(Map<String, dynamic> json) => DeliveryJob(
        id: json['id'] as int,
        name: json['name'] as String,
        phone: json['phone'] as String,
        address: json['address'] as String,
        location: json['location'] as String,
        note: json['note'] as String,
        items: [
          for (final item in json['items'] as List)
            OrderItem.fromJson(item as Map<String, dynamic>),
        ],
        total: json['total'] as int,
        isOnline: json['payment'] == 'online',
        isPaid: json['paid'] == 1,
        status: json['status'] as String,
        expected: DateTime.tryParse(json['expected'] as String),
        pickup: DateTime.tryParse(json['pickup'] as String)?.toLocal(),
        isLate: json['isLate'] as bool,
      );
}