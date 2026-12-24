import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/delivery_line.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/utils/price_format.dart';

/// Pieces, coupon, delivery, platform fee and total of the chosen pieces.
class PriceDetails extends StatelessWidget {
  const PriceDetails({super.key});

  static const _green = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    final bag = Get.find<BagController>();

    return Obx(() {
      final count = bag.selectedCount;
      final discount = bag.discount;
      final fee = bag.platformFeeNow;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _line(
            'Price ($count ${count == 1 ? 'piece' : 'pieces'})',
            formatPrice(bag.itemsTotal),
          ),
          if (discount > 0)
            _line(
              'Coupon ${bag.coupon.value!.code}',
              '− ${formatPrice(discount)}',
              color: _green,
            ),
          if (count > 0)
            DeliveryLine(
              rule: bag.deliveryRule.value,
              itemsTotal: bag.itemsTotal,
            ),
          if (fee > 0) _line('Platform fee', formatPrice(fee)),
          const Divider(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total to pay',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                formatPrice(bag.total),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (discount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'You save ${formatPrice(discount)} on this order',
                style: const TextStyle(
                  color: _green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _line(String text, String amount, {Color? color}) {
    final style = TextStyle(color: color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(text, style: style)),
          const SizedBox(width: 12),
          Text(amount, style: style),
        ],
      ),
    );
  }
}