import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';

/// Saves data on this device, separately for each account.
/// Someone who is not signed in has their own "guest" data.
class AccountStorage {
  static final _storage = GetStorage();

  static String guestKey(String name) => name;

  static String currentKey(String name) {
    final user = Get.find<AuthController>().currentUser.value;
    return user == null ? guestKey(name) : '${name}_${user.id}';
  }

  static dynamic read(String key) => _storage.read<dynamic>(key);

  static Future<void> write(String key, dynamic value) =>
      _storage.write(key, value);

  static Future<void> remove(String key) => _storage.remove(key);

  /// Earlier versions kept whole photos here. They can fill the browser
  /// storage, and then nothing else can be saved.
  static Future<void> removeOldPhotos() async {
    for (final key in ['products', 'hero_images', 'category_images']) {
      if (_storage.hasData(key)) await _storage.remove(key);
    }
  }
}