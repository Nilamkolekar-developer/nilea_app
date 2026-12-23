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
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'metal': metal,
        'price': price,
        'category': category,
        'image': image,
        'tag': tag,
        'collections': collections,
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
      );
}