import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/services/account_storage.dart';

/// Pieces the customer saved. Kept on this device for each account.
class WishlistController extends GetxController {
  static const _name = 'wishlist';

  final ids = <int>{}.obs;

  final _auth = Get.find<AuthController>();
  final _products = Get.find<ProductController>();
  late String _key;

  /// Leaves out pieces that are no longer in the shop.
  List<ProductModel> get products =>
      _products.products.where((p) => ids.contains(p.id)).toList();

  @override
  void onInit() {
    super.onInit();
    _key = AccountStorage.currentKey(_name);
    ids.assignAll(_read(_key));
    ever(_auth.currentUser, (_) => _changeAccount());
  }

  bool contains(int id) => ids.contains(id);

  void toggle(int id) {
    if (!ids.remove(id)) ids.add(id);
    _save();
  }

  void _changeAccount() {
    final key = AccountStorage.currentKey(_name);
    if (key == _key) return;

    final saved = _read(key);
    // A customer keeps what they chose before signing in.
    if (_auth.isLoggedIn && !_auth.isAdmin) {
      final guestKey = AccountStorage.guestKey(_name);
      saved.addAll(_read(guestKey));
      AccountStorage.remove(guestKey);
    }
    _key = key;
    ids.assignAll(saved);
    _save();
  }

  Set<int> _read(String key) {
    final saved = AccountStorage.read(key);
    return saved is List ? saved.whereType<int>().toSet() : <int>{};
  }

  void _save() => AccountStorage.write(_key, ids.toList());
}