import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';

class ShopBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ShopController());
  }
}
