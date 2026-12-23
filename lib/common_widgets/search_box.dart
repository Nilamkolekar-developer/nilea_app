import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/product_photo.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/price_format.dart';
import 'package:jewellery_app/utils/product_search.dart';

/// Search field that is always in the header. Matching products show below it
/// while the customer types.
class SearchBox extends StatefulWidget {
  const SearchBox({super.key});

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  static const _maxShown = 5;

  final _text = TextEditingController();
  final _focus = FocusNode();
  final _products = Get.find<ProductController>();

  /// Changes the words in the empty field: "Search Rings", "Search Payal"...
  late final Timer _hintTimer;
  int _hint = 0;

  @override
  void initState() {
    super.initState();
    _hintTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_text.text.isEmpty) setState(() => _hint++);
    });
  }

  @override
  void dispose() {
    _hintTimer.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _hintText {
    const types = DummyDataService.categories;
    return 'Search ${types[_hint % types.length].name}';
  }

  Iterable<ProductModel> _find(String text) {
    final query = text.trim();
    if (query.isEmpty) return const [];
    return _products.products.where((p) => matchesSearch(p, query)).toList();
  }

  void _close() {
    _text.clear();
    _focus.unfocus();
  }

  void _showAll() {
    final query = _text.text.trim();
    if (query.isEmpty) {
      _focus.requestFocus();
      return;
    }
    _close();
    openShop(ShopFilter(search: query));
  }

  void _openProduct(ProductModel product) {
    _close();
    Get.toNamed(Routes.product(product.id));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) => RawAutocomplete<ProductModel>(
        textEditingController: _text,
        focusNode: _focus,
        displayStringForOption: (product) => product.name,
        optionsBuilder: (value) => _find(value.text),
        onSelected: _openProduct,
        fieldViewBuilder: (_, text, focus, __) => _field(text, focus),
        optionsViewBuilder: (_, __, products) => Align(
          alignment: Alignment.topLeft,
          child: _results(products.toList(), constraints.maxWidth),
        ),
      ),
    );
  }

  Widget _field(TextEditingController text, FocusNode focus) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );

    return SizedBox(
      height: 44,
      child: TextField(
        controller: text,
        focusNode: focus,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _showAll(),
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          hintText: _hintText,
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 15),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          enabledBorder: border(AppColors.textMuted, 1),
          focusedBorder: border(AppColors.gold, 2),
          suffixIcon: IconButton(
            tooltip: 'Search',
            onPressed: _showAll,
            icon: const Icon(Icons.search, color: AppColors.textMuted),
          ),
        ),
      ),
    );
  }

  Widget _results(List<ProductModel> products, double fieldWidth) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: AppColors.surface,
        elevation: 6,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: fieldWidth,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final product in products.take(_maxShown))
                  _result(product),
                TextButton(
                  onPressed: _showAll,
                  child: Text(
                    products.length == 1
                        ? 'See in the shop'
                        : 'See all ${products.length} pieces',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _result(ProductModel product) {
    return ListTile(
      key: ValueKey(product.id),
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      onTap: () => _openProduct(product),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 44,
          height: 44,
          child: ProductPhoto(product: product, iconSize: 22),
        ),
      ),
      title: Text(
        product.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14),
      ),
      subtitle: Text(
        '${product.category} · ${formatPrice(product.price)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}