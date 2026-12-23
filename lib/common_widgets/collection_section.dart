import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/store_image.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/category/category_controller.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/models/collection_model.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';

/// Cards for each material and style.
class CollectionSection extends StatelessWidget {
  const CollectionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= AppConstants.tabletBreakpoint;

    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.isDesktop(width) ? 64 : 16,
        vertical: 56,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            children: [
              Text(
                'Shop by Style',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'From the office to the party',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 32),
              GridView.count(
                crossAxisCount: isWide ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                crossAxisSpacing: isWide ? 24 : 12,
                mainAxisSpacing: isWide ? 24 : 12,
                childAspectRatio: isWide ? 2.1 : 1.05,
                children: [
                  for (final collection in DummyDataService.collections)
                    _CollectionCard(collection: collection, isWide: isWide),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection, required this.isWide});

  final CollectionModel collection;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<CategoryController>();
    final auth = Get.find<AuthController>();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: collection.colors,
              ),
            ),
          ),
          Obx(() {
            final url = store.collectionPhotoUrl(collection.name);
            if (url == null) {
              return Align(
                alignment: const Alignment(0.85, -0.6),
                child: Icon(
                  collection.icon,
                  size: isWide ? 72 : 48,
                  color: Colors.white24,
                ),
              );
            }
            return Stack(
              fit: StackFit.expand,
              children: [
                StoreImage(url: url, fallback: const SizedBox.shrink()),
                // Dark fade so the name is readable on any photo.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.3, 1],
                      colors: [Color(0x00000000), Color(0xCC000000)],
                    ),
                  ),
                ),
              ],
            );
          }),
          Padding(
            padding: EdgeInsets.all(isWide ? 24 : 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  collection.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontSize: isWide ? 24 : 18,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  collection.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => openShop(ShopFilter(collection: collection.name)),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Obx(
              () => auth.isAdmin
                  ? ElevatedButton.icon(
                      onPressed: () =>
                          store.pickCollectionPhoto(collection.name),
                      icon: const Icon(Icons.photo_camera_outlined, size: 16),
                      label: const Text(
                        'Photo',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}