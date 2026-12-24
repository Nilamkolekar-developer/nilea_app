import 'dart:convert';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/models/coupon_model.dart';
import 'package:jewellery_app/models/delivery_model.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/models/rewards_model.dart';
import 'package:jewellery_app/services/account_storage.dart';
import 'package:jewellery_app/services/api_service.dart';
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
  static const _laterName = 'bag_later';
  static const maxQuantity = 10;

  final _auth = Get.find<AuthController>();
  final _products = Get.find<ProductController>();

  /// "product id|size" -> quantity. Each size is a separate line.
  final _quantities = <String, int>{}.obs;
  late String _storageKey;

  /// Keys of the lines the customer does not order now. Others are ticked.
  final _later = <String>{}.obs;
  late String _laterKey;

  static String keyOf(int id, String size) => '$id|$size';

  @override
  void onInit() {
    super.onInit();
    _storageKey = AccountStorage.currentKey(_name);
    _quantities.assignAll(_read(_storageKey));
    _laterKey = AccountStorage.currentKey(_laterName);
    _later.addAll(_readLater(_laterKey));
    ever(_quantities, (_) => _save());
    ever(_later, (_) => _saveLater());
    ever(_auth.currentUser, (_) {
      _changeAccount();
      loadRewards();
    });
    loadRewards();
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

  /// The pieces to order now. A single piece needs no tick.
  List<BagLine> get selectedLines {
    final all = lines;
    if (all.length < 2) return all;
    return all.where((line) => !_later.contains(line.key)).toList();
  }

  int get selectedCount =>
      selectedLines.fold(0, (sum, line) => sum + line.quantity);

  bool isSelected(BagLine line) => !_later.contains(line.key);

  void select(BagLine line, bool selected) =>
      selected ? _later.remove(line.key) : _later.add(line.key);

  void selectAll(bool selected) =>
      _later.assignAll(selected ? <String>{} : lines.map((l) => l.key));

  /// All pieces, also those that are not ticked.
  int get count => lines.fold(0, (sum, line) => sum + line.quantity);

  /// Set by the server.
  final deliveryRule = const DeliveryModel().obs;

  /// Added to every order. 0 hides it. Set by the server.
  final platformFee = 0.obs;

  /// Coupons that every customer can see. Set by the server.
  final offers = <CouponModel>[].obs;

  /// The coupon the customer chose.
  final coupon = Rxn<CouponModel>();

  /// First order and loyalty offers. Null until the server has replied.
  final rewards = Rxn<RewardsModel>();

  /// The customer took the coupon off, so it is not put back.
  bool _couponRemoved = false;

  /// Loads the customer's own offers and uses the first one by itself.
  Future<void> loadRewards() async {
    final account = _auth.currentUser.value?.id;
    final RewardsModel loaded;
    try {
      loaded = RewardsModel.fromJson(await ApiService.getRewards());
    } on ApiException {
      // The customer can still order. The bag page tries again.
      return;
    }
    if (account != _auth.currentUser.value?.id) return;
    rewards.value = loaded;
    if (coupon.value == null && !_couponRemoved && loaded.available.isNotEmpty) {
      coupon.value = loaded.available.first;
    }
  }

  void removeCoupon() {
    _couponRemoved = true;
    coupon.value = null;
  }

  /// Returns null if it worked, otherwise what is wrong.
  Future<String?> applyCoupon(String code) async {
    try {
      coupon.value = CouponModel.fromJson(await ApiService.checkCoupon(code));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// True if the customer can pay online right after ordering. Otherwise the
  /// shop sends a payment link. Set by the server.
  final canPayOnline = false.obs;

  /// Days from the order to the delivery. 0 is not known. Set by the server.
  final deliveryDays = 0.obs;

  /// Days after delivery to ask for a return. 0 is never. Set by the server.
  final returnDays = 0.obs;

  // The amounts below are for the ticked pieces only.

  int get itemsTotal => selectedLines.fold(0, (sum, line) => sum + line.total);

  int get delivery => deliveryRule.value.chargeFor(itemsTotal);

  int get discount => coupon.value?.discountFor(itemsTotal) ?? 0;

  int get platformFeeNow => itemsTotal == 0 ? 0 : platformFee.value;

  /// What the customer pays. The server calculates the same.
  int get total => itemsTotal - discount + delivery + platformFeeNow;

  bool get needsSize => selectedLines.any((line) => line.needsSize);

  /// True if one more of [product] can go in the bag.
  bool hasRoomFor(ProductModel product) {
    final stock = product.stock;
    return stock == null || _countOf(lines, product) < stock;
  }

  /// All sizes together, because the shop counts them together.
  static int _countOf(List<BagLine> lines, ProductModel product) => lines
      .where((line) => line.product.id == product.id)
      .fold(0, (sum, line) => sum + line.quantity);

  /// "Sold out" or "Only 1 left", or null if there are enough.
  String? stockProblem(BagLine line) {
    final stock = line.product.stock;
    if (stock == null) return null;
    if (stock == 0) return 'Sold out';
    final selected = selectedLines;
    return selected.any((other) => other.key == line.key) &&
            _countOf(selected, line.product) > stock
        ? 'Only $stock left'
        : null;
  }

  /// The ticked pieces cannot be ordered like this.
  bool get hasStockProblem =>
      selectedLines.any((line) => stockProblem(line) != null);

  /// Returns false if the bag already has the most allowed.
  bool add(int id, {String size = ''}) {
    final key = keyOf(id, size);
    final quantity = _quantities[key] ?? 0;
    if (quantity >= maxQuantity) return false;
    final product = _products.products.firstWhereOrNull((p) => p.id == id);
    if (product != null && !hasRoomFor(product)) return false;
    _quantities[key] = quantity + 1;
    // Someone who adds a piece wants it now.
    _later.remove(key);
    return true;
  }

  void removeOne(BagLine line) {
    if (line.quantity <= 1) {
      remove(line);
    } else {
      _quantities[line.key] = line.quantity - 1;
    }
  }

  void remove(BagLine line) {
    _quantities.remove(line.key);
    _later.remove(line.key);
  }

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
    if (_later.remove(line.key)) _later.add(newKey);
  }

  /// Takes out the pieces that were ordered. The others stay in the bag.
  void removeOrdered() {
    for (final line in selectedLines) {
      remove(line);
    }
    coupon.value = null;
    _couponRemoved = false;
    rewards.value = null;
    loadRewards();
  }

  void _changeAccount() {
    final key = AccountStorage.currentKey(_name);
    if (key == _storageKey) return;

    final saved = _read(key);
    final laterKey = AccountStorage.currentKey(_laterName);
    final later = _readLater(laterKey);
    // A customer keeps what they added before signing in.
    if (_auth.isLoggedIn && !_auth.isAdmin) {
      final guestKey = AccountStorage.guestKey(_name);
      _read(guestKey).forEach((line, quantity) {
        final total = (saved[line] ?? 0) + quantity;
        saved[line] = total > maxQuantity ? maxQuantity : total;
      });
      AccountStorage.remove(guestKey);
      final guestLater = AccountStorage.guestKey(_laterName);
      later.addAll(_readLater(guestLater));
      AccountStorage.remove(guestLater);
    }
    _storageKey = key;
    _quantities.assignAll(saved);
    _save();
    _laterKey = laterKey;
    _later.assignAll(later);
    coupon.value = null;
    _couponRemoved = false;
    rewards.value = null;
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

  static Set<String> _readLater(String key) {
    final saved = AccountStorage.read(key);
    return saved is List ? saved.whereType<String>().toSet() : {};
  }

  void _saveLater() => AccountStorage.write(_laterKey, _later.toList());

  void _save() => AccountStorage.write(
        _storageKey,
        jsonEncode(Map<String, int>.of(_quantities)),
      );
}