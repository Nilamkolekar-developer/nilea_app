import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/coupon_box.dart';
import 'package:jewellery_app/common_widgets/delivery_date.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/price_details.dart';
import 'package:jewellery_app/common_widgets/product_photo.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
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
                    if (lines.length > 1) _SelectAll(lines: lines),
                    for (final line in lines)
                      _BagItem(
                        key: ValueKey(line.key),
                        line: line,
                        problem: bag.stockProblem(line),
                        canAdd: line.quantity < BagController.maxQuantity &&
                            bag.hasRoomFor(line.product),
                        // One piece alone is always ordered.
                        isSelected:
                            lines.length > 1 ? bag.isSelected(line) : null,
                      ),
                  ],
                );
                final summary = _Summary(
                  hasPieces: bag.selectedLines.isNotEmpty,
                  needsSize: bag.needsSize,
                  hasStockProblem: bag.hasStockProblem,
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

/// Ticks or unticks every piece.
class _SelectAll extends StatelessWidget {
  const _SelectAll({required this.lines});

  final List<BagLine> lines;

  @override
  Widget build(BuildContext context) {
    final bag = Get.find<BagController>();

    return Obx(() {
      final selected = lines.where(bag.isSelected).length;
      final all = selected == lines.length;

      return CheckboxListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: AppColors.primary,
        tristate: true,
        // A line in the box means that only some are ticked.
        value: all ? true : (selected == 0 ? false : null),
        onChanged: (_) => bag.selectAll(!all),
        title: const Text('Select all'),
        secondary: Text('$selected of ${lines.length} chosen'),
      );
    });
  }
}

class _BagItem extends StatelessWidget {
  const _BagItem({
    super.key,
    required this.line,
    required this.isSelected,
    required this.problem,
    required this.canAdd,
  });

  final BagLine line;

  /// "Sold out" or "Only 1 left", or null.
  final String? problem;

  /// One more is allowed and in stock.
  final bool canAdd;

  /// Null hides the checkbox.
  final bool? isSelected;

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
          if (isSelected != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                label: 'Order ${product.name}',
                child: Checkbox(
                  value: isSelected,
                  activeColor: AppColors.primary,
                  onChanged: (value) => bag.select(line, value ?? false),
                ),
              ),
            ),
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
                if (problem != null)
                  Text(
                    problem!,
                    style: const TextStyle(
                      color: Color(0xFFC62828),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
                          onPressed: canAdd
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
    required this.hasPieces,
    required this.needsSize,
    required this.hasStockProblem,
  });

  /// At least one piece is ticked.
  final bool hasPieces;
  final bool needsSize;
  final bool hasStockProblem;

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
          const CouponBox(),
          const Divider(height: 36, color: AppColors.divider),
          const PriceDetails(),
          const SizedBox(height: 8),
          const DeliveryDate(),
          const SizedBox(height: 12),
          if (needsSize) ...[
            const Text(
              'Choose a size for each ring and bangle to continue.',
              style: TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
            const SizedBox(height: 12),
          ],
          if (hasStockProblem) ...[
            const Text(
              'Some pieces are not available. Take them out or choose fewer.',
              style: TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
            const SizedBox(height: 12),
          ],
          if (!hasPieces) ...[
            const Text(
              'Tick the pieces you want to order.',
              style: TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
            const SizedBox(height: 12),
          ],
          ElevatedButton(
            onPressed: needsSize || hasStockProblem || !hasPieces
                ? null
                : () => navigateTo(Routes.checkoutScreen),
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