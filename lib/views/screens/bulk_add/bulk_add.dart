import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/services/image_picker_service.dart';
import 'package:jewellery_app/services/photo_editor.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

/// One photo that becomes one product.
class _NewProduct {
  _NewProduct(this.photo, String name, String price)
      : name = TextEditingController(text: name),
        price = TextEditingController(text: price);

  Uint8List photo;
  final TextEditingController name;
  final TextEditingController price;

  /// Why it could not be added.
  String? error;

  void dispose() {
    name.dispose();
    price.dispose();
  }
}

/// Adds many products of the same type at once. Admin only.
class BulkAddScreen extends StatefulWidget {
  const BulkAddScreen({super.key});

  @override
  State<BulkAddScreen> createState() => _BulkAddScreenState();
}

class _BulkAddScreenState extends State<BulkAddScreen> {
  static final _categories =
      DummyDataService.categories.map((c) => c.name).toList();

  final _auth = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _material = TextEditingController();
  final _stock = TextEditingController();
  final _items = <_NewProduct>[];
  final _styles = <String>{};

  String _category = _categories.first;
  bool _picking = false;
  bool _saving = false;
  int _done = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _name.text = _singular(_category);
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _material.dispose();
    _stock.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  String _singular(String category) => category.endsWith('s')
      ? category.substring(0, category.length - 1)
      : category;

  /// The first free number, so "Payal 21" comes after "Payal 20".
  int _nextNumber(String name) {
    final pattern = RegExp('^${RegExp.escape(name)} (\\d+)\$');
    final names = [
      for (final p in Get.find<ProductController>().products) p.name,
      for (final item in _items) item.name.text.trim(),
    ];
    var last = 0;
    for (final n in names) {
      final number = int.tryParse(pattern.firstMatch(n)?.group(1) ?? '') ?? 0;
      if (number > last) last = number;
    }
    return last + 1;
  }

  Future<void> _choosePhotos() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _picking = true);
    try {
      final photos = await ImagePickerService.pickMany();
      if (!mounted) return;
      final name = _name.text.trim();
      var number = _nextNumber(name);
      setState(() {
        for (final photo in photos) {
          _items.add(_NewProduct(photo, '$name ${number++}', _price.text));
        }
      });
    } catch (_) {
      AppMessage.error('Photos not opened', 'Please choose them again.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _useNameAndPriceForAll() {
    if (!_formKey.currentState!.validate()) return;
    final name = _name.text.trim();
    setState(() {
      for (final item in _items) {
        item.name.text = '';
        item.price.text = _price.text;
      }
      var number = _nextNumber(name);
      for (final item in _items) {
        item.name.text = '$name ${number++}';
      }
    });
  }

  Future<void> _crop(_NewProduct item) async {
    final photo = await PhotoEditor.crop(item.photo, PhotoShape.product);
    if (photo != null && mounted) setState(() => item.photo = photo);
  }

  void _remove(_NewProduct item) {
    setState(() => _items.remove(item));
    // Its text fields are still on screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => item.dispose());
  }

  Future<void> _addAll() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _done = 0;
      _total = _items.length;
    });

    var added = 0;
    for (final item in _items.toList()) {
      try {
        final image = await ApiService.uploadImage(item.photo);
        await ApiService.addProduct(
          ProductModel(
            id: 0,
            name: item.name.text.trim(),
            metal: _material.text.trim(),
            price: int.parse(item.price.text),
            category: _category,
            image: image,
            collections: _styles.toList(),
            stock: int.tryParse(_stock.text),
          ),
        );
        added++;
        if (!mounted) break;
        _remove(item);
      } on ApiException catch (e) {
        item.error = e.message;
        if (e.needsLogin) {
          _auth.logout();
          break;
        }
      }
      if (!mounted) break;
      setState(() => _done++);
    }

    await Get.find<StoreController>().load();
    if (!mounted) return;
    setState(() => _saving = false);

    if (added == _total) {
      AppMessage.success('All added', '$added products are now in the shop.');
      navigateTo(Routes.shopScreen);
    } else {
      AppMessage.error(
        '$added of $_total added',
        'The rest are still on this page with the reason.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      showAnnouncement: false,
      showFooter: false,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Obx(
                () => _auth.isAdmin ? _form(context) : const _SignInFirst(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _form(BuildContext context) {
    final busy = _picking || _saving;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add Many Products',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Fill in what is the same for all, then choose the photos. '
            'Each photo becomes one product.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            value: _category,
            items: [
              for (final c in _categories)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: busy
                ? null
                : (value) {
                    if (value == null) return;
                    setState(() {
                      _category = value;
                      _name.text = _singular(value);
                    });
                  },
            decoration: _decoration('Type'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            enabled: !busy,
            validator: _required,
            decoration: _decoration('Name (a number is added to it)'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _price,
            enabled: !busy,
            validator: _validPrice,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _decoration('Price (₹)'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _material,
            enabled: !busy,
            validator: _required,
            decoration: _decoration('Material (e.g. Oxidised metal)'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _stock,
            enabled: !busy,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            decoration: _decoration('Pieces of each one (empty: not counted)'),
          ),
          const SizedBox(height: 16),
          const Text('Styles (choose one or more)'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in DummyDataService.collections)
                FilterChip(
                  label: Text(c.name),
                  selected: _styles.contains(c.name),
                  onSelected: busy
                      ? null
                      : (on) => setState(
                            () => on
                                ? _styles.add(c.name)
                                : _styles.remove(c.name),
                          ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: busy ? null : _choosePhotos,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(
              _picking
                  ? 'Opening photos...'
                  : (_items.isEmpty ? 'Choose photos' : 'Choose more photos'),
            ),
          ),
          if (_items.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_items.length} products',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: busy ? null : _useNameAndPriceForAll,
                  child: const Text('Use name and price for all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in _items)
              _ItemRow(
                key: ObjectKey(item),
                item: item,
                enabled: !busy,
                validName: _required,
                validPrice: _validPrice,
                onRemove: () => _remove(item),
                onCrop: () => _crop(item),
              ),
            const SizedBox(height: 16),
            if (_saving) ...[
              LinearProgressIndicator(value: _done / _total),
              const SizedBox(height: 12),
            ],
            ElevatedButton(
              onPressed: busy ? null : _addAll,
              child: Text(
                _saving
                    ? 'ADDING ${_done + 1 > _total ? _total : _done + 1} OF $_total...'
                    : 'ADD ${_items.length} PRODUCTS',
              ),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      );

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  String? _validPrice(String? value) =>
      (int.tryParse(value ?? '') ?? 0) > 0 ? null : 'Enter a price';
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    super.key,
    required this.item,
    required this.enabled,
    required this.validName,
    required this.validPrice,
    required this.onRemove,
    required this.onCrop,
  });

  final _NewProduct item;
  final bool enabled;
  final FormFieldValidator<String> validName;
  final FormFieldValidator<String> validPrice;
  final VoidCallback onRemove;
  final VoidCallback onCrop;

  @override
  Widget build(BuildContext context) {
    final error = item.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: error == null ? AppColors.divider : Colors.redAccent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  item.photo,
                  width: 64,
                  height: 64,
                  cacheWidth: 192,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    width: 64,
                    height: 64,
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: item.name,
                  enabled: enabled,
                  validator: validName,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: item.price,
                  enabled: enabled,
                  validator: validPrice,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Price (₹)'),
                ),
              ),
              IconButton(
                tooltip: 'Crop',
                onPressed: enabled ? onCrop : null,
                icon: const Icon(Icons.crop, size: 18),
              ),
              IconButton(
                tooltip: 'Remove',
                onPressed: enabled ? onRemove : null,
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

class _SignInFirst extends StatelessWidget {
  const _SignInFirst();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          Text('Sign in as admin to add products.', style: AppTextStyles.body),
          SizedBox(height: 20),
          ElevatedButton(onPressed: openLogin, child: Text('SIGN IN')),
        ],
      ),
    );
  }
}