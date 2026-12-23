import 'package:jewellery_app/services/account_storage.dart';

/// Delivery details from the last order.
class DeliveryDetails {
  const DeliveryDetails({
    required this.name,
    required this.phone,
    required this.street,
    required this.city,
    required this.pincode,
    required this.location,
  });

  final String name;
  final String phone;
  final String street;
  final String city;
  final String pincode;

  /// "latitude,longitude", or empty if the address was typed.
  final String location;

  String get address => '$street, $city - $pincode';

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'street': street,
        'city': city,
        'pincode': pincode,
        'location': location,
      };

  factory DeliveryDetails.fromJson(Map<String, dynamic> json) =>
      DeliveryDetails(
        name: json['name'] as String,
        phone: json['phone'] as String,
        street: json['street'] as String,
        city: json['city'] as String,
        pincode: json['pincode'] as String,
        location: json['location'] as String,
      );
}

/// Keeps the delivery details on this device, separately for each account.
class SavedDetailsService {
  static const _name = 'delivery_details';

  static String get _key => AccountStorage.currentKey(_name);

  static DeliveryDetails? load() {
    final saved = AccountStorage.read(_key);
    if (saved is! Map) return null;
    try {
      return DeliveryDetails.fromJson(Map<String, dynamic>.from(saved));
    } catch (_) {
      remove();
      return null;
    }
  }

  static Future<void> save(DeliveryDetails details) =>
      AccountStorage.write(_key, details.toJson());

  static Future<void> remove() => AccountStorage.remove(_key);
}