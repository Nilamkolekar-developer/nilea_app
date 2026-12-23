import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/product_tile.dart';
import 'package:jewellery_app/logic/controller/wishlist/wishlist_controller.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlist = Get.find<WishlistController>();
    final width = MediaQuery.of(context).size.width;

    return PageLayout(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppConstants.isDesktop(width) ? 64 : 16,
            vertical: 40,
          ),
          child: Obx(() {
            final items = wishlist.products;
            if (items.isEmpty) return const _EmptyWishlist();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Your Wishlist',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                GridView.count(
                  crossAxisCount: AppConstants.gridColumns(width),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.7,
                  children: [
                    for (final p in items)
                      ProductTile(key: ValueKey(p.id), product: p),
                  ],
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  const _EmptyWishlist();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.favorite_border, size: 64, color: AppColors.gold),
            const SizedBox(height: 16),
            Text(
              'Your wishlist is empty',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap the heart on a piece to save it here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => navigateTo(Routes.shopScreen),
              child: const Text('START SHOPPING'),
            ),
          ],
        ),
      ),
    );
  }
}