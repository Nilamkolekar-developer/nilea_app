import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/delivery_line.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/product_photo.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/models/delivery_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/price_format.dart';
import 'package:jewellery_app/utils/product_sizes.dart';

class BagScreen extends StatelessWidget {
  const BagScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bag = Get.find<BagController>();
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return PageLayout(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 64 : 16,
            vertical: 40,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Obx(() {
                final lines = bag.lines;
                if (lines.isEmpty) return const _EmptyBag();

                final items = Column(
                  children: [
                    for (final line in lines)
                      _BagItem(key: ValueKey(line.key), line: line),
                  ],
                );
                final summary = _Summary(
                  count: bag.count,
                  itemsTotal: bag.itemsTotal,
                  delivery: bag.deliveryRule.value,
                  total: bag.total,
                  needsSize: bag.needsSize,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Your Bag',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: items),
                          const SizedBox(width: 32),
                          SizedBox(width: 340, child: summary),
                        ],
                      )
                    else ...[
                      items,
                      const SizedBox(height: 8),
                      summary,
                    ],
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _BagItem extends StatelessWidget {
  const _BagItem({super.key, required this.line});

  final BagLine line;

  @override
  Widget build(BuildContext context) {
    final bag = Get.find<BagController>();
    final product = line.product;
    final sizes = sizesFor(product.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Get.toNamed(Routes.product(product.id)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 96,
                height: 96,
                child: ProductPhoto(product: product, iconSize: 36),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontSize: 17),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => bag.remove(line),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
                Text(product.metal, style: AppTextStyles.caption),
                if (sizes.isNotEmpty)
                  DropdownButton<String>(
                    value: sizes.contains(line.size) ? line.size : null,
                    hint: const Text(
                      'Choose size',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    items: [
                      for (final size in sizes)
                        DropdownMenuItem(
                          value: size,
                          child: Text('Size $size'),
                        ),
                    ],
                    onChanged: (size) {
                      if (size != null) bag.setSize(line, size);
                    },
                  ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'One less',
                          onPressed: () => bag.removeOne(line),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('${line.quantity}'),
                        IconButton(
                          tooltip: 'One more',
                          onPressed: line.quantity < BagController.maxQuantity
                              ? () => bag.add(product.id, size: line.size)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    Text(
                      formatPrice(line.total),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.count,
    required this.itemsTotal,
    required this.delivery,
    required this.total,
    required this.needsSize,
  });

  final int count;
  final int itemsTotal;
  final DeliveryModel delivery;
  final int total;
  final bool needsSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$count ${count == 1 ? 'piece' : 'pieces'}',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 8),
          DeliveryLine(rule: delivery, itemsTotal: itemsTotal),
          Row(
            children: [
              const Text('Total', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  formatPrice(total),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (needsSize) ...[
            const Text(
              'Choose a size for each ring and bangle to continue.',
              style: TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
            const SizedBox(height: 12),
          ],
          ElevatedButton(
            onPressed:
                needsSize ? null : () => navigateTo(Routes.checkoutScreen),
            child: const Text('CONTINUE'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => navigateTo(Routes.shopScreen),
            child: const Text('Keep shopping'),
          ),
        ],
      ),
    );
  }
}

class _EmptyBag extends StatelessWidget {
  const _EmptyBag();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: AppColors.gold,
          ),
          const SizedBox(height: 16),
          Text(
            'Your bag is empty',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Find a piece you love and add it here.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => navigateTo(Routes.shopScreen),
            child: const Text('START SHOPPING'),
          ),
        ],
      ),
    );
  }
}