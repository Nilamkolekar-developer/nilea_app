import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/utils/app_enums.dart';
import 'package:jewellery_app/utils/price_ranges.dart';
import 'package:jewellery_app/utils/product_search.dart';

/// Used when there is no price filter.
const allPrices = 'All';

/// What the shop page shows when it opens.
class ShopFilter {
  const ShopFilter({
    this.category = 'All',
    this.collection = 'All',
    this.price = allPrices,
    this.search = '',
    this.sort = SortOption.featured,
  });

  final String category;
  final String collection;

  /// One of the names in [priceRanges].
  final String price;
  final String search;
  final SortOption sort;
}

/// Opens the shop with [filter], also when the shop is already open.
void openShop([ShopFilter filter = const ShopFilter()]) {
  if (Get.isRegistered<ShopController>()) {
    Get.find<ShopController>().apply(filter);
  }
  if (Get.currentRoute != Routes.shopScreen) {
    Get.toNamed(Routes.shopScreen, arguments: filter);
  }
}

class ShopController extends GetxController {
  final List<String> types = [
    for (final c in DummyDataService.categories) c.name,
  ];

  final List<String> styles = [
    for (final c in DummyDataService.collections) c.name,
  ];

  final List<String> prices = priceRanges.keys.toList();

  /// Nothing selected means everything is shown.
  final selectedTypes = <String>{}.obs;
  final selectedStyles = <String>{}.obs;
  final selectedPrice = allPrices.obs;
  final search = ''.obs;
  final sort = SortOption.featured.obs;

  final _products = Get.find<ProductController>();

  @override
  void onInit() {
    super.onInit();
    final filter = Get.arguments;
    if (filter is ShopFilter) apply(filter);
  }

  void apply(ShopFilter filter) {
    selectedTypes.assignAll({
      if (filter.category != 'All') filter.category,
    });
    selectedStyles.assignAll({
      if (filter.collection != 'All') filter.collection,
    });
    selectedPrice.value = filter.price;
    search.value = filter.search;
    sort.value = filter.sort;
  }

  bool _hasType(ProductModel p) =>
      selectedTypes.isEmpty || selectedTypes.contains(p.category);

  bool _hasStyle(ProductModel p) =>
      selectedStyles.isEmpty || p.collections.any(selectedStyles.contains);

  bool _hasPrice(ProductModel p) => _isUnder(p, selectedPrice.value);

  bool _isUnder(ProductModel p, String price) {
    final limit = priceRanges[price];
    return limit == null || p.price < limit;
  }

  Iterable<ProductModel> get _searched {
    final query = search.value;
    return _products.products.where((p) => matchesSearch(p, query));
  }

  // How many pieces the customer gets with each choice, together with the
  // filters that are already on.
  int typeCount(String type) => _searched
      .where((p) => p.category == type && _hasStyle(p) && _hasPrice(p))
      .length;

  int styleCount(String style) => _searched
      .where((p) => p.collections.contains(style) && _hasType(p) && _hasPrice(p))
      .length;

  int priceCount(String price) => _searched
      .where((p) => _isUnder(p, price) && _hasType(p) && _hasStyle(p))
      .length;

  List<ProductModel> get visibleProducts {
    final list = _searched
        .where((p) => _hasType(p) && _hasStyle(p) && _hasPrice(p))
        .toList();

    switch (sort.value) {
      case SortOption.newest:
        list.sort((a, b) => b.id.compareTo(a.id));
        break;
      case SortOption.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.featured:
        break;
    }
    return list;
  }

  int get filterCount =>
      selectedTypes.length +
      selectedStyles.length +
      (selectedPrice.value == allPrices ? 0 : 1);

  void toggleType(String type) => _toggle(selectedTypes, type);

  void toggleStyle(String style) => _toggle(selectedStyles, style);

  /// Only one price at a time. The same price again removes it.
  void togglePrice(String price) =>
      selectedPrice.value = selectedPrice.value == price ? allPrices : price;

  void _toggle(RxSet<String> selected, String name) {
    if (!selected.remove(name)) selected.add(name);
  }

  void clearFilters() {
    selectedTypes.clear();
    selectedStyles.clear();
    selectedPrice.value = allPrices;
  }

  void clearSearch() => search.value = '';

  void setSort(SortOption option) => sort.value = option;
}