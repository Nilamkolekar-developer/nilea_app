import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/logic/controller/category/category_controller.dart';
import 'package:jewellery_app/logic/controller/hero/hero_controller.dart';
import 'package:jewellery_app/logic/controller/order/order_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/review/review_controller.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/logic/controller/wishlist/wishlist_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController(), permanent: true);
    Get.put(ProductController(), permanent: true);
    Get.put(CategoryController(), permanent: true);
    Get.put(HeroController(), permanent: true);
    Get.put(WishlistController(), permanent: true);
    Get.put(ReviewController(), permanent: true);
    Get.put(BagController(), permanent: true);
    Get.put(OrderController(), permanent: true);
    // Last, because it fills the controllers above.
    Get.put(StoreController(), permanent: true);
  }
}