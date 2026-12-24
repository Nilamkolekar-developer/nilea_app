import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/logic/controller/category/category_controller.dart';
import 'package:jewellery_app/logic/controller/hero/hero_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/review/review_controller.dart';
import 'package:jewellery_app/models/coupon_model.dart';
import 'package:jewellery_app/models/delivery_model.dart';
import 'package:jewellery_app/services/api_service.dart';

/// Loads products and photos from the server for admins and customers.
class StoreController extends GetxController {
  static const _cacheKey = 'store_cache';
  static const _refreshEvery = Duration(seconds: 20);

  final _storage = GetStorage();
  Timer? _timer;
  int _lastRequest = 0;
  String? _shown;

  @override
  void onInit() {
    super.onInit();
    _showCache();
    load();
    _timer = Timer.periodic(_refreshEvery, (_) => load());
  }

  /// Shows the last known shop while the server is loading.
  void _showCache() {
    final raw = _storage.read<String>(_cacheKey);
    if (raw == null) return;
    try {
      _apply(jsonDecode(raw) as Map<String, dynamic>);
      _shown = raw;
    } catch (_) {
      _storage.remove(_cacheKey);
    }
  }

  Future<void> load() async {
    final request = ++_lastRequest;
    Get.find<ReviewController>().loadWaiting();
    try {
      final data = await ApiService.getStore();
      // A newer request has started, so this reply may be out of date.
      if (request != _lastRequest) return;

      final raw = jsonEncode(data);
      if (raw == _shown) return;
      _apply(data);
      _shown = raw;
      await _storage.write(_cacheKey, raw);
    } on ApiException {
      // Keep showing the last known shop. The timer tries again.
    }
  }

  void _apply(Map<String, dynamic> data) {
    Get.find<ProductController>().showProducts(data['products'] as List);
    Get.find<CategoryController>()
        .showImages(data['categories'] as Map<String, dynamic>);
    Get.find<HeroController>().showImages(data['hero'] as Map<String, dynamic>);
    final bag = Get.find<BagController>();
    bag.deliveryRule.value =
        DeliveryModel.fromJson(data['delivery'] as Map<String, dynamic>?);
    bag.platformFee.value = data['platformFee'] as int? ?? 0;
    bag.offers.assignAll([
      for (final item in data['offers'] as List? ?? [])
        CouponModel.fromJson(item as Map<String, dynamic>),
    ]);
    bag.canPayOnline.value = data['onlinePayment'] as bool? ?? false;
    bag.deliveryDays.value = data['deliveryDays'] as int? ?? 0;
    bag.returnDays.value = data['returnDays'] as int? ?? 0;
    Get.find<ReviewController>().showReviews(data['reviews'] as List? ?? []);
  }

  /// Runs an admin change, then reloads the shop.
  /// Returns false and shows a message if the change failed.
  Future<bool> saveChange(Future<void> Function() change) async {
    try {
      await change();
    } on ApiException catch (e) {
      if (e.needsLogin) Get.find<AuthController>().logout();
      AppMessage.error('Not saved', e.message);
      return false;
    }
    await load();
    return true;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}