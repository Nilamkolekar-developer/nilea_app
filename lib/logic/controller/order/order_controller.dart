import 'dart:async';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/order_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/guest_orders_service.dart';

/// The server's answer to a new order.
class PlacedOrder {
  const PlacedOrder({
    required this.id,
    required this.total,
    required this.payNow,
  });

  final int id;
  final int total;

  /// True if the order is confirmed only after an online payment.
  final bool payNow;
}

class OrderController extends GetxController {
  /// All orders, newest first. Only the admin can load these.
  final orders = <OrderModel>[].obs;

  /// Delivery people: account -> name.
  final riders = <int, String>{}.obs;
  final isLoading = false.obs;
  final loadError = Rxn<String>();

  static const _refreshEvery = Duration(seconds: 20);

  final _auth = Get.find<AuthController>();
  Timer? _timer;

  /// Orders that wait for the admin: new ones, returns and late ones.
  int get newCount => orders.where((o) => o.needsAdmin).length;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.currentUser, (_) {
      // Customer details must not stay on screen after logout.
      if (_auth.isAdmin) {
        loadOrders();
      } else {
        orders.clear();
        riders.clear();
      }
    });
    // The admin may already be signed in from last time.
    loadOrders();
    // Does nothing unless the admin is signed in.
    _timer = Timer.periodic(_refreshEvery, (_) => loadOrders());
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  /// Orders the ticked pieces. Returns null if it failed. The bag stays full
  /// while an online order is not paid.
  Future<PlacedOrder?> placeOrder({
    required String key,
    required String name,
    required String phone,
    required String address,
    required String location,
    required bool payOnline,
    required String note,
  }) async {
    final bag = Get.find<BagController>();
    final store = Get.find<StoreController>();
    PlacedOrder? placed;

    final sent = await store.saveChange(() async {
      final result = await ApiService.placeOrder({
        'key': key,
        'name': name,
        'phone': phone,
        'address': address,
        'location': location,
        'payment': payOnline ? 'online' : 'cod',
        'note': note,
        'items': [
          for (final line in bag.selectedLines)
            {
              'id': line.product.id,
              'quantity': line.quantity,
              'size': line.size,
            },
        ],
        // One that does not fit this order is left out.
        'coupon': bag.discount > 0 ? bag.coupon.value!.code : '',
        'total': bag.total,
      });
      placed = PlacedOrder(
        id: result['id'] as int,
        total: result['total'] as int,
        payNow: result['payNow'] as bool? ?? false,
      );
    });
    if (!sent) {
      // A price may have changed, so show the latest ones.
      store.load();
      return null;
    }
    // An account finds its orders on the server, a guest only by the key.
    if (!_auth.isLoggedIn) await GuestOrdersService.add(key);
    if (placed?.payNow == false) bag.removeOrdered();
    return placed;
  }

  Future<void> loadOrders() async {
    if (!_auth.isAdmin || isLoading.value) return;
    isLoading.value = true;
    loadError.value = null;
    try {
      final data = await ApiService.getOrders();
      if (!_auth.isAdmin) return;
      riders.assignAll({
        for (final rider in data['riders'] as List? ?? [])
          rider['id'] as int: rider['name'] as String,
      });
      orders.assignAll([
        for (final item in data['orders'] as List)
          OrderModel.fromJson(item as Map<String, dynamic>),
      ]);
    } on ApiException catch (e) {
      loadError.value = e.message;
      if (e.needsLogin) _auth.logout();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setPaid(int id, bool paid) async {
    final saved = await Get.find<StoreController>()
        .saveChange(() => ApiService.setOrderPaid(id, paid));
    if (saved) await loadOrders();
  }

  Future<void> setRider(int id, int rider) async {
    final saved = await Get.find<StoreController>()
        .saveChange(() => ApiService.setOrderRider(id, rider));
    if (saved) await loadOrders();
  }

  Future<void> setRefunded(int id, bool refunded) async {
    final saved = await Get.find<StoreController>()
        .saveChange(() => ApiService.setOrderRefunded(id, refunded));
    if (saved) await loadOrders();
  }

  Future<void> setExpected(int id, DateTime day, String note) async {
    final saved = await Get.find<StoreController>()
        .saveChange(() => ApiService.setOrderExpected(id, day, note));
    if (saved) await loadOrders();
  }

  /// [pickup] is only for "Pickup planned", the others only for "Shipped".
  Future<void> setStatus(
    int id,
    String status, {
    String courier = '',
    String tracking = '',
    String trackingUrl = '',
    DateTime? pickup,
  }) async {
    final saved = await Get.find<StoreController>().saveChange(
      () => ApiService.setOrderStatus(
        id,
        status,
        courier: courier,
        tracking: tracking,
        trackingUrl: trackingUrl,
        pickup: pickup,
      ),
    );
    if (saved) await loadOrders();
  }
}