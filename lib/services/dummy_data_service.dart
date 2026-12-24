import 'package:flutter/material.dart';
import 'package:jewellery_app/models/category_model.dart';
import 'package:jewellery_app/models/collection_model.dart';
import 'package:jewellery_app/models/product_model.dart';

class DummyDataService {
  static const _photos = 'assets/images/categories';

  /// Types of jewellery. To add one, such as 'Necklaces', add it here.
  static const categories = [
    CategoryModel(
      'Rings',
      Icons.circle_outlined,
      dummyPhoto: '$_photos/ring.png',
    ),
    CategoryModel(
      'Bracelets',
      Icons.link,
      dummyPhoto: '$_photos/bracelet.jpg',
    ),
    CategoryModel(
      'Payal',
      Icons.auto_awesome,
      dummyPhoto: '$_photos/payal.jpg',
    ),
    CategoryModel(
      'Mangalsutra',
      Icons.favorite_outline,
      dummyPhoto: '$_photos/mangalsutr.png',
    ),
    CategoryModel(
      'Jhumke',
      Icons.star_outline,
      dummyPhoto: '$_photos/jhumke.png',
    ),
    // Toe rings. The icon shows until there is a photo.
    CategoryModel(
      'Jodavi',
      Icons.all_inclusive,
      dummyPhoto: '$_photos/jodavi.jpg',
    ),
  ];

  /// Materials and styles. One product can be in several of them.
  /// To add one later, such as '18 Carat', add it here.
  static const collections = [
    CollectionModel(
      '1 Gram Gold',
      'The gold look for every day',
      Icons.brightness_7_outlined,
      [Color(0xFFB8860B), Color(0xFF6B4A00)],
    ),
    CollectionModel(
      'Oxidised',
      'Dark, bold and traditional',
      Icons.brightness_3_outlined,
      [Color(0xFF6B6E76), Color(0xFF2B2D33)],
    ),
    CollectionModel(
      'Silver',
      'Light, bright and simple',
      Icons.ac_unit,
      [Color(0xFF7F93A8), Color(0xFF3E4F61)],
    ),
    CollectionModel(
      'Gen Z',
      'Fun pieces to mix and match',
      Icons.bolt_outlined,
      [Color(0xFFB0578D), Color(0xFF5B2A6B)],
    ),
    CollectionModel(
      'Office Wear',
      'Small, neat and light',
      Icons.work_outline,
      [Color(0xFF4F6F64), Color(0xFF223A33)],
    ),
    CollectionModel(
      'Party Wear',
      'Made to be noticed',
      Icons.celebration_outlined,
      [Color(0xFF9B2C40), Color(0xFF3F0D18)],
    ),
  ];

  static const products = [
    ProductModel(
      id: 1,
      name: 'Classic Stone Ring',
      metal: '1 gram gold plated',
      price: 499,
      category: 'Rings',
      collections: ['1 Gram Gold', 'Party Wear'],
    ),
    ProductModel(
      id: 2,
      name: 'Green Cocktail Ring',
      metal: '1 gram gold plated, green stone',
      price: 599,
      category: 'Rings',
      collections: ['1 Gram Gold', 'Party Wear'],
    ),
    ProductModel(
      id: 3,
      name: 'Ghungroo Payal',
      metal: 'Oxidised metal',
      price: 399,
      category: 'Payal',
      collections: ['Oxidised', 'Gen Z'],
    ),
    ProductModel(
      id: 4,
      name: 'Slim Stone Bracelet',
      metal: '1 gram gold plated',
      price: 449,
      category: 'Bracelets',
      collections: ['1 Gram Gold', 'Office Wear'],
    ),
    ProductModel(
      id: 5,
      name: 'Daily Wear Mangalsutra',
      metal: '1 gram gold plated, black beads',
      price: 899,
      category: 'Mangalsutra',
      collections: ['1 Gram Gold', 'Office Wear'],
    ),
    ProductModel(
      id: 6,
      name: 'Festive Jhumke',
      metal: '1 gram gold plated',
      price: 699,
      category: 'Jhumke',
      collections: ['1 Gram Gold', 'Party Wear'],
    ),
    ProductModel(
      id: 7,
      name: 'Purple Stone Jhumke',
      metal: 'Mixed metal, purple stones',
      price: 349,
      category: 'Jhumke',
      collections: ['Gen Z'],
    ),
    ProductModel(
      id: 8,
      name: 'Boho Charm Bracelet',
      metal: 'Oxidised metal',
      price: 299,
      category: 'Bracelets',
      collections: ['Oxidised', 'Gen Z'],
    ),
  ];

  /// Dummy photos for the sample products only, by product name.
  /// Shown until the admin adds a real photo.
  static const productPhotos = {
    'Classic Stone Ring': '$_photos/ring.png',
    'Green Cocktail Ring': '$_photos/coktailring.png',
    'Ghungroo Payal': '$_photos/payal.jpg',
    'Slim Stone Bracelet': '$_photos/bracelet.jpg',
    'Daily Wear Mangalsutra': '$_photos/mangalsutr.png',
    'Festive Jhumke': '$_photos/jhumke.png',
    'Purple Stone Jhumke': '$_photos/purpleearings.png',
    'Boho Charm Bracelet': '$_photos/charm_bracelet.jpg',
  };
}