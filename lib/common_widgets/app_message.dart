import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/themes/app_colors.dart';

/// Short messages shown at the top of the screen.
class AppMessage {
  static void success(String title, String message) =>
      _show(title, message, Icons.check_circle, const Color(0xFF2E7D32));

  static void error(String title, String message) =>
      _show(title, message, Icons.error, const Color(0xFFC62828));

  static void info(String title, String message) =>
      _show(title, message, Icons.info, AppColors.gold);

  static void _show(String title, String message, IconData icon, Color color) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      maxWidth: 440,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      borderRadius: 12,
      backgroundColor: AppColors.surface,
      colorText: AppColors.textDark,
      icon: Icon(icon, color: color, size: 28),
      borderColor: color,
      borderWidth: 1,
      duration: const Duration(seconds: 4),
      animationDuration: const Duration(milliseconds: 400),
      boxShadows: const [
        BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, 4)),
      ],
    );
  }
}