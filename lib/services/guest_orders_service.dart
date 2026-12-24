import 'package:jewellery_app/services/account_storage.dart';

/// Remembers the orders that were placed on this device without an account.
/// The key of an order proves that this customer placed it.
class GuestOrdersService {
  static const _name = 'order_keys';
  static const _max = 50;

  static String get _key => AccountStorage.guestKey(_name);

  static List<String> load() {
    final saved = AccountStorage.read(_key);
    return saved is List ? saved.whereType<String>().toList() : [];
  }

  /// Newest first. Very old ones are dropped.
  static Future<void> add(String orderKey) => AccountStorage.write(
        _key,
        [orderKey, ...load().where((key) => key != orderKey)]
            .take(_max)
            .toList(),
      );
}