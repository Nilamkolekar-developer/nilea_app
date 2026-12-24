import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/product_photo.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/price_format.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.isWishlisted,
    required this.onWishlistTap,
    required this.onTap,
  });

  final ProductModel product;
  final bool isWishlisted;
  final VoidCallback onWishlistTap;
  final VoidCallback onTap;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Color(_hovering ? 0x2E000000 : 0x12000000),
                blurRadius: _hovering ? 20 : 8,
                offset: Offset(0, _hovering ? 8 : 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRect(
                      child: AnimatedScale(
                        scale: _hovering ? 1.06 : 1,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                        child: Opacity(
                          opacity: product.isSoldOut ? 0.45 : 1,
                          child: ProductPhoto(product: product),
                        ),
                      ),
                    ),
                    if (product.isSoldOut)
                      const Positioned(
                        top: 12,
                        left: 12,
                        child: _Tag('Sold out', color: Color(0xFFC62828)),
                      )
                    else if (product.tag.isNotEmpty)
                      Positioned(top: 12, left: 12, child: _Tag(product.tag)),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _HeartButton(
                        isOn: widget.isWishlisted,
                        onPressed: widget.onWishlistTap,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.metal,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          formatPrice(product.price),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (product.isLow)
                          Expanded(
                            child: Text(
                              'Only ${product.stock} left',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFC62828),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.color});

  final String text;

  /// Null uses the color of the tag.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isNew = text == 'New';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? (isNew ? AppColors.primary : AppColors.gold),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
          color:
              isNew || color != null ? Colors.white : AppColors.primary,
        ),
      ),
    );
  }
}

class _HeartButton extends StatelessWidget {
  const _HeartButton({required this.isOn, required this.onPressed});

  final bool isOn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isOn ? 'Remove from wishlist' : 'Add to wishlist',
      onPressed: onPressed,
      icon: Icon(
        isOn ? Icons.favorite : Icons.favorite_border,
        size: 20,
        color: isOn ? Colors.redAccent : AppColors.primary,
      ),
      style: IconButton.styleFrom(backgroundColor: AppColors.surface),
    );
  }
}