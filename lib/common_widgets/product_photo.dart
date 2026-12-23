import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/store_image.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';

/// The product photo, or a dummy photo or icon if there is none.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({super.key, required this.product, this.iconSize = 72});

  final ProductModel product;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final icon = ColoredBox(
      color: AppColors.goldLight,
      child: Center(
        child: Icon(
          Icons.diamond_outlined,
          size: iconSize,
          color: AppColors.gold,
        ),
      ),
    );
    final dummyPhoto = DummyDataService.productPhotos[product.name];

    return StoreImage(
      url: product.imageUrl,
      fallback: dummyPhoto == null
          ? icon
          : Image.asset(
              dummyPhoto,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => icon,
            ),
    );
  }
}