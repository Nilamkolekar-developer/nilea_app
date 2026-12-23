import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/product_tile.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/app_enums.dart';

/// The products that were added last.
class NewArrivals extends StatelessWidget {
  const NewArrivals({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<ProductController>();

    return Obx(() {
      final items = store.products.toList()
        ..sort((a, b) => b.id.compareTo(a.id));
      return _ProductSection(
        title: 'New Arrivals',
        subtitle: 'The latest pieces in our shop',
        products: items,
        rows: 2,
        onViewAll: () => openShop(const ShopFilter(sort: SortOption.newest)),
      );
    });
  }
}

/// Products the admin tagged as Bestseller. Hidden if there are none.
class Bestsellers extends StatelessWidget {
  const Bestsellers({super.key});

  static const _tag = 'Bestseller';

  @override
  Widget build(BuildContext context) {
    final store = Get.find<ProductController>();

    return Obx(
      () => _ProductSection(
        title: 'Bestsellers',
        subtitle: 'Loved by our customers',
        products: store.products.where((p) => p.tag == _tag).toList(),
        rows: 1,
        onViewAll: () => openShop(const ShopFilter(search: _tag)),
      ),
    );
  }
}

class _ProductSection extends StatelessWidget {
  const _ProductSection({
    required this.title,
    required this.subtitle,
    required this.products,
    required this.rows,
    required this.onViewAll,
  });

  final String title;
  final String subtitle;
  final List<ProductModel> products;
  final int rows;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.of(context).size.width;
    final columns = AppConstants.gridColumns(width);
    // A phone has only two columns, so it always gets two rows.
    final shown = columns * (columns == 2 ? 2 : rows);
    final gap = columns == 2 ? 12.0 : 24.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.isDesktop(width) ? 64 : 16,
        vertical: 56,
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 32),
          GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            childAspectRatio: 0.7,
            children: [
              for (final p in products.take(shown))
                ProductTile(key: ValueKey(p.id), product: p),
            ],
          ),
          if (products.length > shown) ...[
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: onViewAll,
              child: const Text('VIEW ALL'),
            ),
          ],
        ],
      ),
    );
  }
}