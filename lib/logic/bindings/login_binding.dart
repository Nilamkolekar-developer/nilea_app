import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/login/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginController());
  }
}