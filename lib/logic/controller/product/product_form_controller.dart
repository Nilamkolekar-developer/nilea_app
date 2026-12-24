import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/services/photo_editor.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

class ProductFormController extends GetxController {
  ProductFormController({this.product, required this.onSaved});

  final ProductModel? product;

  /// Closes the form.
  final VoidCallback onSaved;

  /// Also has the product's own category, if it is no longer in the list.
  late final List<String> categories = {
    ...DummyDataService.categories.map((c) => c.name),
    if (product != null) product!.category,
  }.toList();

  late final List<String> allCollections = {
    ...DummyDataService.collections.map((c) => c.name),
    ...?product?.collections,
  }.toList();

  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final metal = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController();
  final category = ''.obs;
  final tag = ''.obs;
  final collections = <String>[].obs;

  /// A newly chosen photo, not uploaded yet.
  final newPhoto = Rxn<Uint8List>();
  final isSaving = false.obs;

  final _products = Get.find<ProductController>();

  bool get isEdit => product != null;

  @override
  void onInit() {
    super.onInit();
    final p = product;
    name.text = p?.name ?? '';
    metal.text = p?.metal ?? '';
    price.text = p?.price.toString() ?? '';
    stock.text = p?.stock?.toString() ?? '';
    category.value = p?.category ?? categories.first;
    tag.value = p?.tag ?? '';
    collections.assignAll(p?.collections ?? []);
  }

  void toggleCollection(String name) {
    if (!collections.remove(name)) collections.add(name);
  }

  Future<void> pickImage() async {
    final bytes = await PhotoEditor.open(
      PhotoShape.product,
      url: product?.imageUrl,
    );
    if (bytes != null) newPhoto.value = bytes;
  }

  Future<void> save() async {
    if (isSaving.value || !formKey.currentState!.validate()) return;

    isSaving.value = true;
    final saved = await _products.saveProduct(
      ProductModel(
        id: product?.id ?? 0,
        name: name.text.trim(),
        metal: metal.text.trim(),
        price: int.parse(price.text.trim()),
        category: category.value,
        image: product?.image,
        tag: tag.value,
        collections: collections.toList(),
        // Empty is not counted.
        stock: int.tryParse(stock.text),
      ),
      isNew: !isEdit,
      stockBefore: product?.stock,
      newPhoto: newPhoto.value,
    );
    isSaving.value = false;

    // On failure the form stays open so nothing typed is lost.
    if (saved) onSaved();
  }

  String? requiredField(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  String? validPrice(String? value) {
    final n = int.tryParse(value?.trim() ?? '');
    return (n == null || n <= 0) ? 'Enter a valid price' : null;
  }

  @override
  void onClose() {
    name.dispose();
    metal.dispose();
    price.dispose();
    stock.dispose();
    super.onClose();
  }
}