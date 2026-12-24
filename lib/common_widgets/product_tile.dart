import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/product_card.dart';
import 'package:jewellery_app/common_widgets/product_form_sheet.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/wishlist/wishlist_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/photo_editor.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final products = Get.find<ProductController>();
    final wishlist = Get.find<WishlistController>();
    final auth = Get.find<AuthController>();

    return Obx(() {
      final current = products.products.firstWhere(
        (p) => p.id == product.id,
        orElse: () => product,
      );

      return Column(
        children: [
          Expanded(
            child: ProductCard(
              product: current,
              isWishlisted: wishlist.contains(current.id),
              onWishlistTap: () => wishlist.toggle(current.id),
              onTap: () => Get.toNamed(Routes.product(current.id)),
            ),
          ),
          if (auth.isAdmin) ProductAdminActions(product: current),
        ],
      );
    });
  }
}

class ProductAdminActions extends StatelessWidget {
  const ProductAdminActions({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final products = Get.find<ProductController>();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Text(
            product.stock == null
                ? 'Stock: not counted'
                : 'Stock: ${product.stock}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: product.isSoldOut || product.isLow
                  ? Colors.redAccent
                  : AppColors.primary,
            ),
          ),
          _buttons(products),
        ],
      ),
    );
  }

  Widget _buttons(ProductController products) {
    return Row(
      children: [
        _action(
          icon: Icons.photo_camera_outlined,
          label: 'Photo',
          onTap: () => _changePhoto(products),
        ),
        _action(
          icon: Icons.edit_outlined,
          label: 'Edit',
          onTap: () => showProductForm(product: product),
        ),
        _action(
          icon: Icons.delete_outline,
          label: 'Delete',
          color: Colors.redAccent,
          onTap: () => _confirmDelete(products),
        ),
      ],
    );
  }

  Widget _action({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.primary,
  }) {
    return Expanded(
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16, color: color),
        label: Text(label, style: TextStyle(fontSize: 12, color: color)),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        ),
      ),
    );
  }

  Future<void> _changePhoto(ProductController products) async {
    final bytes = await PhotoEditor.open(
      PhotoShape.product,
      url: product.imageUrl,
    );
    if (bytes != null) {
      await products.saveProduct(
        product,
        isNew: false,
        stockBefore: product.stock,
        newPhoto: bytes,
      );
    }
  }

  void _confirmDelete(ProductController products) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete product?'),
        content: Text('"${product.name}" will be removed from the shop.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              products.deleteProduct(product.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}