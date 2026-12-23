import 'dart:convert';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/models/delivery_model.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/services/account_storage.dart';
import 'package:jewellery_app/utils/product_sizes.dart';

class BagLine {
  const BagLine(this.product, this.size, this.quantity);

  final ProductModel product;

  /// Empty if the piece has no size, or it is not chosen yet.
  final String size;
  final int quantity;

  String get key => BagController.keyOf(product.id, size);

  int get total => product.price * quantity;

  bool get needsSize => size.isEmpty && sizesFor(product.category).isNotEmpty;

  String get title => size.isEmpty
      ? '${product.name} × $quantity'
      : '${product.name} (size $size) × $quantity';
}

/// The customer's bag. Kept on this device for each account.
class BagController extends GetxController {
  static const _name = 'bag';
  static const maxQuantity = 10;

  final _auth = Get.find<AuthController>();
  final _products = Get.find<ProductController>();

  /// "product id|size" -> quantity. Each size is a separate line.
  final _quantities = <String, int>{}.obs;
  late String _storageKey;

  static String keyOf(int id, String size) => '$id|$size';

  @override
  void onInit() {
    super.onInit();
    _storageKey = AccountStorage.currentKey(_name);
    _quantities.assignAll(_read(_storageKey));
    ever(_quantities, (_) => _save());
    ever(_auth.currentUser, (_) => _changeAccount());
  }

  /// Uses the current products, so prices are always up to date
  /// and deleted products are left out.
  List<BagLine> get lines {
    final result = <BagLine>[];
    for (final entry in _quantities.entries) {
      final split = entry.key.indexOf('|');
      final id = int.tryParse(entry.key.substring(0, split));
      final product = _products.products.firstWhereOrNull((p) => p.id == id);
      if (product == null) continue;
      result.add(
        BagLine(product, entry.key.substring(split + 1), entry.value),
      );
    }
    return result;
  }

  int get count => lines.fold(0, (sum, line) => sum + line.quantity);

  /// Set by the server.
  final deliveryRule = const DeliveryModel().obs;

  int get itemsTotal => lines.fold(0, (sum, line) => sum + line.total);

  int get delivery => deliveryRule.value.chargeFor(itemsTotal);

  /// What the customer pays, with delivery.
  int get total => itemsTotal + delivery;

  bool get needsSize => lines.any((line) => line.needsSize);

  /// Returns false if the bag already has the most allowed.
  bool add(int id, {String size = ''}) {
    final key = keyOf(id, size);
    final quantity = _quantities[key] ?? 0;
    if (quantity >= maxQuantity) return false;
    _quantities[key] = quantity + 1;
    return true;
  }

  void removeOne(BagLine line) {
    if (line.quantity <= 1) {
      remove(line);
    } else {
      _quantities[line.key] = line.quantity - 1;
    }
  }

  void remove(BagLine line) => _quantities.remove(line.key);

  /// Changes the size and keeps the line in its place.
  void setSize(BagLine line, String size) {
    if (size == line.size) return;
    final newKey = keyOf(line.product.id, size);
    final updated = <String, int>{};
    for (final entry in _quantities.entries) {
      final key = entry.key == line.key ? newKey : entry.key;
      final quantity = (updated[key] ?? 0) + entry.value;
      updated[key] = quantity > maxQuantity ? maxQuantity : quantity;
    }
    _quantities.assignAll(updated);
  }

  void clear() => _quantities.clear();

  void _changeAccount() {
    final key = AccountStorage.currentKey(_name);
    if (key == _storageKey) return;

    final saved = _read(key);
    // A customer keeps what they added before signing in.
    if (_auth.isLoggedIn && !_auth.isAdmin) {
      final guestKey = AccountStorage.guestKey(_name);
      _read(guestKey).forEach((line, quantity) {
        final total = (saved[line] ?? 0) + quantity;
        saved[line] = total > maxQuantity ? maxQuantity : total;
      });
      AccountStorage.remove(guestKey);
    }
    _storageKey = key;
    _quantities.assignAll(saved);
    _save();
  }

  Map<String, int> _read(String key) {
    final raw = AccountStorage.read(key);
    if (raw is! String) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in map.entries)
          // Bags saved before sizes were added have only the id.
          entry.key.contains('|') ? entry.key : '${entry.key}|':
              entry.value as int,
      };
    } catch (_) {
      return {};
    }
  }

  void _save() => AccountStorage.write(
        _storageKey,
        jsonEncode(Map<String, int>.of(_quantities)),
      );
}