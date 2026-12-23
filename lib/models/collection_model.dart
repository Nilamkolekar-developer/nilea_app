import 'package:flutter/material.dart';

/// A material or style, such as '1 Gram Gold' or 'Office Wear'.
class CollectionModel {
  const CollectionModel(this.name, this.subtitle, this.icon, this.colors);

  final String name;
  final String subtitle;
  final IconData icon;

  /// Card background, shown until the admin adds a photo.
  final List<Color> colors;
}