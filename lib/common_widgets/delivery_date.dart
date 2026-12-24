import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';

/// "Thu, 31 Dec" if the customer orders today, or null until the server has
/// told how many days it takes.
String? deliveryDay() {
  final days = Get.find<BagController>().deliveryDays.value;
  if (days <= 0) return null;
  // The date in India, like on the server.
  final now = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
  return DateFormat('EEE, d MMM').format(
    DateTime(now.year, now.month, now.day + days),
  );
}

/// Tells when the piece arrives, before the customer orders.
class DeliveryDate extends StatelessWidget {
  const DeliveryDate({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final day = deliveryDay();
      if (day == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const Icon(
              Icons.local_shipping_outlined,
              size: 20,
              color: AppColors.gold,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'Order today, get it by ',
                  children: [
                    TextSpan(
                      text: day,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}