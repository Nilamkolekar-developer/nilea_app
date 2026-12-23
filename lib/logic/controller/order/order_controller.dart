import 'dart:async';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/order_model.dart';
import 'package:jewellery_app/services/api_service.dart';

class OrderController extends GetxController {
  /// All orders, newest first. Only the admin can load these.
  final orders = <OrderModel>[].obs;
  final isLoading = false.obs;
  final loadError = Rxn<String>();

  static const _refreshEvery = Duration(seconds: 20);

  final _auth = Get.find<AuthController>();
  Timer? _timer;

  int get newCount => orders.where((o) => o.status == 'New').length;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.currentUser, (_) {
      // Customer details must not stay on screen after logout.
      if (_auth.isAdmin) {
        loadOrders();
      } else {
        orders.clear();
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

  /// Sends the bag as an order. Returns the order number, or null if it failed.
  Future<int?> placeOrder({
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
    int? orderId;

    final sent = await store.saveChange(() async {
      orderId = await ApiService.placeOrder({
        'key': key,
        'name': name,
        'phone': phone,
        'address': address,
        'location': location,
        'payment': payOnline ? 'online' : 'cod',
        'note': note,
        'items': [
          for (final line in bag.lines)
            {
              'id': line.product.id,
              'quantity': line.quantity,
              'size': line.size,
            },
        ],
        'total': bag.total,
      });
    });
    if (!sent) {
      // A price may have changed, so show the latest ones.
      store.load();
      return null;
    }
    bag.clear();
    return orderId;
  }

  Future<void> loadOrders() async {
    if (!_auth.isAdmin || isLoading.value) return;
    isLoading.value = true;
    loadError.value = null;
    try {
      final list = await ApiService.getOrders();
      if (!_auth.isAdmin) return;
      orders.assignAll([
        for (final item in list)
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

  Future<void> setStatus(int id, String status) async {
    final saved = await Get.find<StoreController>()
        .saveChange(() => ApiService.setOrderStatus(id, status));
    if (saved) await loadOrders();
  }
}