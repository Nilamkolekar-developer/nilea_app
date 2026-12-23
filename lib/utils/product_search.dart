import 'package:jewellery_app/models/product_model.dart';

/// Other words customers use, and the word used in the shop.
const _sameWords = {
  'anklet': 'payal',
  'paayal': 'payal',
  'pajeb': 'payal',
  'earring': 'jhumk',
  'jhumka': 'jhumk',
  'jhumke': 'jhumk',
  'jhumki': 'jhumk',
  'oxidized': 'oxidised',
  'oxide': 'oxidised',
  'oxidise': 'oxidised',
  'genz': 'gen z',
  'mangalsutr': 'mangalsutra',
  'brecelet': 'bracelet',
};

/// True if the product has every word of [query], in any order.
bool matchesSearch(ProductModel product, String query) {
  final text = [
    product.name,
    product.metal,
    product.category,
    product.tag,
    ...product.collections,
  ].join(' ').toLowerCase();

  return query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .every((word) {
    // "rings" also finds "ring".
    final single = word.length > 3 && word.endsWith('s')
        ? word.substring(0, word.length - 1)
        : word;
    return text.contains(_sameWords[single] ?? single);
  });
}