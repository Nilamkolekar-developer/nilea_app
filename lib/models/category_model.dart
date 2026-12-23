import 'package:flutter/material.dart';
import 'package:jewellery_app/utils/app_urls.dart';

class CategoryModel {
  const CategoryModel(
    this.name,
    this.icon, {
    required this.dummyPhoto,
    this.image,
  });

  final String name;
  final IconData icon;

  /// Photo from the assets folder, shown until the admin adds one.
  final String dummyPhoto;

  /// File name of the photo on the server.
  final String? image;

  String? get imageUrl => image == null ? null : ApiUrls.photo(image!);

  CategoryModel withImage(String? image) =>
      CategoryModel(name, icon, dummyPhoto: dummyPhoto, image: image);
}