import 'package:jewellery_app/utils/app_urls.dart';

class HeroSlide {
  const HeroSlide({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.image,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  /// File name of the photo on the server.
  final String? image;

  String? get imageUrl => image == null ? null : ApiUrls.photo(image!);

  HeroSlide withImage(String? image) => HeroSlide(
        eyebrow: eyebrow,
        title: title,
        subtitle: subtitle,
        image: image,
      );
}