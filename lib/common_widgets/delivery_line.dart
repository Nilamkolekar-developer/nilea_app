import 'package:flutter/material.dart';
import 'package:jewellery_app/models/delivery_model.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/price_format.dart';

/// Shows the delivery charge above the total. Hidden until the shop sets it.
class DeliveryLine extends StatelessWidget {
  const DeliveryLine({super.key, required this.rule, required this.itemsTotal});

  final DeliveryModel rule;
  final int itemsTotal;

  @override
  Widget build(BuildContext context) {
    if (!rule.isSet) return const SizedBox.shrink();
    final charge = rule.chargeFor(itemsTotal);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Delivery')),
              Text(charge == 0 ? 'Free' : formatPrice(charge)),
            ],
          ),
          if (charge > 0 && rule.freeFrom > 0)
            Text(
              'Add ${formatPrice(rule.freeFrom - itemsTotal)} more for free '
              'delivery',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
        ],
      ),
    );
  }
}