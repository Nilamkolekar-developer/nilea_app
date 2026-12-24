import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/store_image.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/category/category_controller.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/models/category_model.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';

/// Large photo cards, one for each category.
class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<CategoryController>();
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= AppConstants.tabletBreakpoint;

    return Padding(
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
                'Shop by Category',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                '1 gram gold, oxidised, silver and more',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 32),
              Obx(() {
                final categories = store.categories.toList();
                final columns = isWide ? 3 : 2;
                final space = isWide ? 24.0 : 12.0;
                // Alone in the last row, "View All" is a bar below the cards.
                final isFull = categories.length % columns == 0;

                return Column(
                  children: [
                    GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      crossAxisSpacing: space,
                      mainAxisSpacing: space,
                      childAspectRatio: isWide ? 1.3 : 0.9,
                      children: [
                        for (final category in categories)
                          _CategoryCard(
                            key: ValueKey(category.name),
                            category: category,
                            isWide: isWide,
                          ),
                        if (!isFull) _AllCard(isWide: isWide),
                      ],
                    ),
                    if (isFull) ...[
                      SizedBox(height: space),
                      SizedBox(
                        height: 76,
                        width: double.infinity,
                        child: _AllCard(isWide: isWide, isBar: true),
                      ),
                    ],
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the shop with every piece.
class _AllCard extends StatelessWidget {
  const _AllCard({required this.isWide, this.isBar = false});

  final bool isWide;

  /// Low and wide, with the icon next to the text.
  final bool isBar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openShop,
        child: Flex(
          direction: isBar ? Axis.horizontal : Axis.vertical,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.diamond_outlined,
              color: AppColors.gold,
              size: isBar ? 28 : 40,
            ),
            const SizedBox(width: 12, height: 12),
            Text(
              'View All',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontSize: isWide ? 26 : 18,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  const _CategoryCard({
    super.key,
    required this.category,
    required this.isWide,
  });

  final CategoryModel category;
  final bool isWide;

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final category = widget.category;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedScale(
            scale: _hovering ? 1.06 : 1,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            child: StoreImage(
              url: category.imageUrl,
              fallback: _DummyPhoto(category: category),
            ),
          ),
          // Dark fade so the name is readable on any photo.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.45, 1],
                colors: [Color(0x00000000), Color(0xCC000000)],
              ),
            ),
          ),
          Positioned(
            left: widget.isWide ? 24 : 14,
            right: widget.isWide ? 24 : 14,
            bottom: widget.isWide ? 20 : 14,
            child: _CardText(name: category.name, isWide: widget.isWide),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () =>
                  openShop(ShopFilter(category: category.name)),
              onHover: (value) => setState(() => _hovering = value),
              child: Semantics(button: true, label: 'Shop ${category.name}'),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Obx(
              () => auth.isAdmin
                  ? _PhotoButton(category: category)
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardText extends StatelessWidget {
  const _CardText({required this.name, required this.isWide});

  final String name;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontSize: isWide ? 26 : 18,
              ),
        ),
        const SizedBox(height: 4),
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Explore',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward, color: Colors.white, size: 14),
          ],
        ),
      ],
    );
  }
}

class _DummyPhoto extends StatelessWidget {
  const _DummyPhoto({required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      category.dummyPhoto,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => ColoredBox(
        color: AppColors.primary,
        child: Icon(category.icon, size: 56, color: AppColors.gold),
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton({required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => Get.find<CategoryController>().pickImage(category),
      icon: const Icon(Icons.photo_camera_outlined, size: 16),
      label: const Text('Photo', style: TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}