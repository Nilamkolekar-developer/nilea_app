import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';

class ProductController extends GetxController {
  final products = <ProductModel>[...DummyDataService.products].obs;

  void showProducts(List<dynamic> list) {
    products.assignAll([
      for (final item in list)
        ProductModel.fromJson(item as Map<String, dynamic>),
    ]);
  }

  /// Adds the product, or updates it when [isNew] is false.
  /// [stockBefore] is the stock before this change.
  /// [newPhoto] is uploaded first and replaces the current photo.
  Future<bool> saveProduct(
    ProductModel product, {
    required bool isNew,
    required int? stockBefore,
    Uint8List? newPhoto,
  }) {
    return Get.find<StoreController>().saveChange(() async {
      final item = newPhoto == null
          ? product
          : product.withImage(await ApiService.uploadImage(newPhoto));

      if (isNew) {
        await ApiService.addProduct(item);
      } else {
        await ApiService.updateProduct(item, stockBefore);
      }
    });
  }

  Future<bool> deleteProduct(int id) => Get.find<StoreController>()
      .saveChange(() => ApiService.deleteProduct(id));
}