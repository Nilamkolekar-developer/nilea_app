import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/routes/routes_string.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  /// True while the page is used to create a new account.
  final isNewAccount = false.obs;

  final _auth = Get.find<AuthController>();

  AuthController get auth => _auth;

  @override
  void onInit() {
    super.onInit();
    _auth.loginError.value = null;
  }

  void changeMode() {
    isNewAccount.toggle();
    _auth.loginError.value = null;
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final done = isNewAccount.value
        ? await _auth.register(name.text, email.text, password.text)
        : await _auth.login(email.text, password.text);
    if (done) Get.offAllNamed(Routes.homeScreen);
  }

  String? validName(String? value) =>
      (value?.trim().isEmpty ?? true) ? 'Enter your name' : null;

  String? validEmail(String? value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid email';

  String? validPassword(String? value) {
    final length = value?.length ?? 0;
    if (length == 0) return 'Enter your password';
    return isNewAccount.value && length < 8
        ? 'Use at least 8 characters'
        : null;
  }

  @override
  void onClose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.onClose();
  }
}