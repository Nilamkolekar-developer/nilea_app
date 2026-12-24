import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/delivery_date.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/product_photo.dart';
import 'package:jewellery_app/common_widgets/product_tile.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/wishlist/wishlist_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/price_format.dart';
import 'package:jewellery_app/utils/product_sizes.dart';
import 'package:jewellery_app/utils/shop_info.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key, required this.id});

  final int? id;

  @override
  Widget build(BuildContext context) {
    final products = Get.find<ProductController>();
    final width = MediaQuery.of(context).size.width;
    final isWide = AppConstants.isDesktop(width);

    return PageLayout(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            isWide ? 64 : 16,
            24,
            isWide ? 64 : 16,
            56,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Obx(() {
                final product =
                    products.products.firstWhereOrNull((p) => p.id == id);
                if (product == null) return const _NotFound();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      onPressed: () => navigateTo(Routes.shopScreen),
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Back to shop'),
                    ),
                    const SizedBox(height: 16),
                    _Details(product: product, isWide: isWide),
                    _Related(product: product, width: width),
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

class _Details extends StatelessWidget {
  const _Details({required this.product, required this.isWide});

  final ProductModel product;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final photo = AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ProductPhoto(product: product, iconSize: 140),
      ),
    );
    final info = _Info(
      key: ValueKey(product.id),
      product: product,
      isWide: isWide,
    );

    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [photo, const SizedBox(height: 24), info],
      );
    }
    return Row(
      children: [
        Expanded(child: photo),
        const SizedBox(width: 56),
        Expanded(child: info),
      ],
    );
  }
}

class _Info extends StatefulWidget {
  const _Info({super.key, required this.product, required this.isWide});

  final ProductModel product;
  final bool isWide;

  @override
  State<_Info> createState() => _InfoState();
}

class _InfoState extends State<_Info> {
  String _size = '';

  void _addToBag() {
    final product = widget.product;
    if (_size.isEmpty && sizesFor(product.category).isNotEmpty) {
      AppMessage.info('Choose your size', 'Then add the piece to your bag.');
      return;
    }
    if (Get.find<BagController>().add(product.id, size: _size)) {
      final name =
          _size.isEmpty ? product.name : '${product.name}, size $_size';
      final day = deliveryDay();
      AppMessage.success(
        'Added to bag',
        day == null ? name : '$name\nOrder today, get it by $day',
      );
    } else {
      final stock = product.stock;
      AppMessage.info(
        'Bag limit reached',
        stock != null && stock < BagController.maxQuantity
            ? 'Only $stock left, and your bag already has '
                '${stock == 1 ? 'it' : 'them'}.'
            : 'You can add up to ${BagController.maxQuantity} of each piece.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isWide = widget.isWide;
    final sizes = sizesFor(product.category);
    final wishlist = Get.find<WishlistController>();
    final titleStyle = Theme.of(context).textTheme.headlineMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.tag.isNotEmpty) ...[
          Text(
            product.tag.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF8A6116),
              fontSize: 12,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          product.name,
          style: titleStyle?.copyWith(fontSize: isWide ? 38 : 28, height: 1.2),
        ),
        const SizedBox(height: 16),
        Text(
          formatPrice(product.price),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        const Divider(height: 48, color: AppColors.divider),
        _row('Material', product.metal),
        const SizedBox(height: 12),
        _row('Category', product.category),
        if (product.collections.isNotEmpty) ...[
          const SizedBox(height: 12),
          _row('Style', product.collections.join(', ')),
        ],
        if (sizes.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            _size.isEmpty ? 'Choose your size' : 'Your size: $_size',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final size in sizes)
                ChoiceChip(
                  label: Text(size),
                  selected: size == _size,
                  onSelected: (_) => setState(() => _size = size),
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(
                    color: size == _size ? Colors.white : AppColors.primary,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        if (product.isSoldOut || product.isLow)
          Text(
            product.isSoldOut
                ? 'This piece is sold out.'
                : 'Only ${product.stock} left',
            style: const TextStyle(
              color: Color(0xFFC62828),
              fontWeight: FontWeight.w600,
            ),
          ),
        if (!product.isSoldOut) const DeliveryDate(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: product.isSoldOut ? null : _addToBag,
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: Text(product.isSoldOut ? 'SOLD OUT' : 'ADD TO BAG'),
              ),
            ),
            const SizedBox(width: 12),
            Obx(() {
              final saved = wishlist.contains(product.id);
              return IconButton.outlined(
                tooltip: saved ? 'Remove from wishlist' : 'Add to wishlist',
                onPressed: () => wishlist.toggle(product.id),
                icon: Icon(
                  saved ? Icons.favorite : Icons.favorite_border,
                  color: saved ? Colors.redAccent : AppColors.primary,
                ),
              );
            }),
          ],
        ),
        if (ShopInfo.whatsapp.isNotEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => LinkService.whatsapp(
              'Hello Nila, I have a question about ${product.name} '
              '(${formatPrice(product.price)}).',
            ),
            icon: const Icon(Icons.chat_outlined, size: 18),
            label: const Text('Ask on WhatsApp'),
          ),
        ],
      ],
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 140, child: Text(label, style: AppTextStyles.body)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, height: 1.6),
          ),
        ),
      ],
    );
  }
}

/// Other pieces, the same category first.
class _Related extends StatelessWidget {
  const _Related({required this.product, required this.width});

  final ProductModel product;
  final double width;

  @override
  Widget build(BuildContext context) {
    final others = Get.find<ProductController>()
        .products
        .where((p) => p.id != product.id)
        .toList();
    final columns = AppConstants.gridColumns(width);
    final items = [
      ...others.where((p) => p.category == product.category),
      ...others.where((p) => p.category != product.category),
    ].take(columns == 3 ? 3 : 4).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 72),
        Text(
          'You May Also Like',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          childAspectRatio: 0.7,
          children: [for (final p in items) ProductTile(product: p)],
        ),
      ],
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Column(
          children: [
            const Text(
              'This piece is no longer available.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => navigateTo(Routes.shopScreen),
              child: const Text('GO TO SHOP'),
            ),
          ],
        ),
      ),
    );
  }
}