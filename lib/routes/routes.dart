import 'package:get/get.dart';
import 'package:jewellery_app/logic/bindings/home_binding.dart';
import 'package:jewellery_app/logic/bindings/login_binding.dart';
import 'package:jewellery_app/logic/bindings/shop_binding.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/views/screens/auth/login.dart';
import 'package:jewellery_app/views/screens/bag/bag.dart';
import 'package:jewellery_app/views/screens/bulk_add/bulk_add.dart';
import 'package:jewellery_app/views/screens/checkout/checkout.dart';
import 'package:jewellery_app/views/screens/deliveries/deliveries.dart';
import 'package:jewellery_app/views/screens/home/home.dart';
import 'package:jewellery_app/views/screens/info/about.dart';
import 'package:jewellery_app/views/screens/info/care.dart';
import 'package:jewellery_app/views/screens/info/contact.dart';
import 'package:jewellery_app/views/screens/info/privacy.dart';
import 'package:jewellery_app/views/screens/info/returns.dart';
import 'package:jewellery_app/views/screens/my_orders/my_orders.dart';
import 'package:jewellery_app/views/screens/orders/orders.dart';
import 'package:jewellery_app/views/screens/product/product.dart';
import 'package:jewellery_app/views/screens/shop/shop.dart';
import 'package:jewellery_app/views/screens/stock/stock.dart';
import 'package:jewellery_app/views/screens/team/team.dart';
import 'package:jewellery_app/views/screens/track/track.dart';
import 'package:jewellery_app/views/screens/wishlist/wishlist.dart';

class AppRoutes {
  static final routes = [
    GetPage(
      name: Routes.homeScreen,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.shopScreen,
      page: () => const ShopScreen(),
      binding: ShopBinding(),
    ),
    GetPage(
      name: Routes.loginScreen,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.productScreen,
      page: () => ProductScreen(id: int.tryParse(Get.parameters['id'] ?? '')),
    ),
    GetPage(
      name: Routes.bagScreen,
      page: () => const BagScreen(),
    ),
    GetPage(
      name: Routes.checkoutScreen,
      page: () => const CheckoutScreen(),
    ),
    GetPage(
      name: Routes.ordersScreen,
      page: () => const OrdersScreen(),
    ),
    GetPage(
      name: Routes.stockScreen,
      page: () => const StockScreen(),
    ),
    GetPage(
      name: Routes.teamScreen,
      page: () => const TeamScreen(),
    ),
    GetPage(
      name: Routes.deliveriesScreen,
      page: () => const DeliveriesScreen(),
    ),
    GetPage(
      name: Routes.wishlistScreen,
      page: () => const WishlistScreen(),
    ),
    GetPage(
      name: Routes.bulkAddScreen,
      page: () => const BulkAddScreen(),
    ),
    GetPage(
      name: Routes.aboutScreen,
      page: () => const AboutScreen(),
    ),
    GetPage(
      name: Routes.contactScreen,
      page: () => const ContactScreen(),
    ),
    GetPage(
      name: Routes.returnsScreen,
      page: () => const ReturnsScreen(),
    ),
    GetPage(
      name: Routes.careScreen,
      page: () => const CareScreen(),
    ),
    GetPage(
      name: Routes.privacyScreen,
      page: () => const PrivacyScreen(),
    ),
    GetPage(
      name: Routes.myOrdersScreen,
      page: () => const MyOrdersScreen(),
    ),
    GetPage(
      name: Routes.trackScreen,
      page: () => const TrackScreen(),
    ),
  ];
}