import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/product_form_sheet.dart';
import 'package:jewellery_app/common_widgets/product_tile.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/app_enums.dart';
import 'package:jewellery_app/views/screens/shop/shop_filters.dart';

class ShopScreen extends GetView<ShopController> {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = AppConstants.isDesktop(width);
    final hPad = isWide ? 64.0 : 16.0;

    return PageLayout(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Home / Shop', style: AppTextStyles.caption),
              const SizedBox(height: 8),
              Text(
                'Shop All Jewellery',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 240, child: ShopFilters()),
                    const SizedBox(width: 40),
                    Expanded(child: _results(width, isWide)),
                  ],
                )
              else
                _results(width, isWide),
            ],
          ),
        ),
      ],
    );
  }

  Widget _results(double width, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Toolbar(
          controller: controller,
          auth: Get.find<AuthController>(),
          isWide: isWide,
        ),
        _ActiveFilters(controller: controller),
        const SizedBox(height: 16),
        Obx(() {
          final items = controller.visibleProducts;
          if (items.isEmpty) return _EmptyState(controller: controller);

          return GridView.count(
            crossAxisCount: AppConstants.shopColumns(width),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 0.7,
            children: items.map((p) => ProductTile(product: p)).toList(),
          );
        }),
      ],
    );
  }
}

/// The search and the filters that are on. Tap the cross to remove one.
class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({required this.controller});

  final ShopController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final search = controller.search.value;
      final price = controller.selectedPrice.value;
      final chips = [
        if (search.isNotEmpty)
          _chip(search, controller.clearSearch, icon: Icons.search),
        for (final type in controller.selectedTypes)
          _chip(type, () => controller.toggleType(type)),
        for (final style in controller.selectedStyles)
          _chip(style, () => controller.toggleStyle(style)),
        if (price != allPrices)
          _chip(price, () => controller.togglePrice(price)),
      ];
      if (chips.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Wrap(spacing: 8, runSpacing: 8, children: chips),
      );
    });
  }

  Widget _chip(String label, VoidCallback onRemove, {IconData? icon}) {
    return InputChip(
      avatar: icon == null ? null : Icon(icon, size: 18),
      label: Text(label),
      onDeleted: onRemove,
      deleteButtonTooltipMessage: 'Remove',
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.controller,
    required this.auth,
    required this.isWide,
  });

  final ShopController controller;
  final AuthController auth;
  final bool isWide;

  static final _smallButton = ElevatedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    minimumSize: Size.zero,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: const TextStyle(fontSize: 12),
  );

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (!isWide)
          Obx(() {
            final count = controller.filterCount;
            return OutlinedButton.icon(
              onPressed: () => showFilterSheet(context),
              icon: const Icon(Icons.tune, size: 18),
              label: Text(count > 0 ? 'Filters ($count)' : 'Filters'),
            );
          }),
        Obx(
          () => Text(
            '${controller.visibleProducts.length} pieces',
            style: AppTextStyles.caption,
          ),
        ),
        Obx(
          () => auth.isAdmin
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => showProductForm(),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add product'),
                      style: _smallButton,
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => Get.toNamed(Routes.bulkAddScreen),
                      icon: const Icon(Icons.library_add_outlined, size: 16),
                      label: const Text('Add many'),
                      style: _smallButton,
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        PopupMenuButton<SortOption>(
          onSelected: controller.setSort,
          itemBuilder: (_) => SortOption.values
              .map((o) => PopupMenuItem(value: o, child: Text(o.label)))
              .toList(),
          child: Obx(
            () => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Sort: ${controller.sort.value.label}'),
                const Icon(Icons.keyboard_arrow_down, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.controller});

  final ShopController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Column(
          children: [
            const Text(
              'No pieces found. Try fewer filters.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                controller.clearSearch();
                controller.clearFilters();
              },
              child: const Text('Show all pieces'),
            ),
          ],
        ),
      ),
    );
  }
}