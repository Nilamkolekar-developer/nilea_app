import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/store_image.dart';
import 'package:jewellery_app/logic/controller/product/product_form_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/themes/app_colors.dart';

Future<void> showProductForm({ProductModel? product}) async {
  if (Get.isRegistered<ProductFormController>()) {
    Get.delete<ProductFormController>(force: true);
  }

  Get.put(
    ProductFormController(
      product: product,
      onSaved: _closeForm,
    ),
  );

  await Get.bottomSheet(
    const ProductFormSheet(),
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
  );
}

/// Get.back() would only close an open message, so close the sheet directly.
void _closeForm() {
  if (Get.isBottomSheetOpen ?? false) Get.key.currentState?.pop();
}

class ProductFormSheet extends GetView<ProductFormController> {
  const ProductFormSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: controller.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.isEdit ? 'Edit product' : 'Add product',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Obx(() {
                final bytes = controller.newPhoto.value;
                final savedUrl = controller.product?.imageUrl;
                return Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 160,
                        width: double.infinity,
                        child: bytes != null
                            ? Image.memory(bytes, fit: BoxFit.cover)
                            : StoreImage(
                                url: savedUrl,
                                fallback: Container(
                                  color: AppColors.goldLight,
                                  child: const Center(
                                    child: Icon(
                                      Icons.diamond_outlined,
                                      size: 48,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: controller.pickImage,
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: Text(
                        bytes == null && savedUrl == null
                            ? 'Choose photo'
                            : 'Change photo',
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 20),
              TextFormField(
                controller: controller.name,
                validator: controller.requiredField,
                decoration: const InputDecoration(
                  labelText: 'Product name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.metal,
                validator: controller.requiredField,
                decoration: const InputDecoration(
                  labelText: 'Material (e.g. 1 gram gold plated)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.price,
                keyboardType: TextInputType.number,
                validator: controller.validPrice,
                decoration: const InputDecoration(
                  labelText: 'Price (₹)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.stock,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                decoration: const InputDecoration(
                  labelText: 'Pieces in stock',
                  helperText: '0 is sold out. Empty is not counted.',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => DropdownButtonFormField<String>(
                  value: controller.category.value,
                  items: controller.categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.category.value = v;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Styles (choose one or more)'),
              const SizedBox(height: 8),
              Obx(() {
                final chosen = controller.collections.toList();
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in controller.allCollections)
                      FilterChip(
                        label: Text(name),
                        selected: chosen.contains(name),
                        onSelected: (_) => controller.toggleCollection(name),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 16),
              Obx(
                () => DropdownButtonFormField<String>(
                  value: controller.tag.value,
                  items: ProductModel.tags
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(t.isEmpty ? 'No tag' : t),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.tag.value = v;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Tag',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Obx(() {
                final saving = controller.isSaving.value;
                final label = controller.isEdit ? 'SAVE CHANGES' : 'ADD PRODUCT';
                return ElevatedButton(
                  onPressed: saving ? null : controller.save,
                  child: Text(saving ? 'SAVING...' : label),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}