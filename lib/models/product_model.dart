import 'package:jewellery_app/utils/app_urls.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.metal,
    required this.price,
    required this.category,
    this.image,
    this.tag = '',
    this.collections = const [],
    this.stock,
  });

  final int id;
  final String name;
  final String metal;
  final int price;
  final String category;

  /// File name of the photo on the server.
  final String? image;

  /// 'New', 'Bestseller' or empty.
  final String tag;

  /// Materials and styles, such as '1 Gram Gold' and 'Party Wear'.
  final List<String> collections;

  /// Pieces that are left. Null is not counted, so it never sells out.
  final int? stock;

  static const _lowFrom = 3;

  bool get isSoldOut => stock == 0;

  /// Few are left, so the customer sees the number.
  bool get isLow => !isSoldOut && (stock ?? _lowFrom + 1) <= _lowFrom;

  static const tags = ['', 'New', 'Bestseller'];

  String? get imageUrl => image == null ? null : ApiUrls.photo(image!);

  ProductModel withImage(String? image) => ProductModel(
        id: id,
        name: name,
        metal: metal,
        price: price,
        category: category,
        image: image,
        tag: tag,
        collections: collections,
        stock: stock,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'metal': metal,
        'price': price,
        'category': category,
        'image': image,
        'tag': tag,
        'collections': collections,
        'stock': stock,
      };

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'] as int,
        name: json['name'] as String,
        metal: json['metal'] as String,
        price: json['price'] as int,
        category: json['category'] as String,
        image: json['image'] as String?,
        tag: json['tag'] as String? ?? '',
        collections: List<String>.from(json['collections'] as List? ?? []),
        stock: json['stock'] as int?,
      );
}