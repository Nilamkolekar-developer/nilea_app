import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/about_info.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/views/screens/info/about_sections.dart';
import 'package:jewellery_app/views/screens/info/info_sections.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  /// Shown only while testing, until the real story is written.
 static const _sampleStory =
    'Born from a love for timeless Indian artistry and everyday elegance, '
    'Nila is a newly launched jewellery brand bringing you a complete '
    'collection of 1-gram gold and oxidised '
    'mangalsutras, pendants, bracelets, and payals to grand bridal sets.\n'
    'Whether you\'re looking for a delicate daily-wear mangalsutra, a '
    'statement oxidised bracelet, a traditional payal, or a complete bridal '
    'set for your big day, every piece at Nila is handpicked for its fine '
    'detailing, comfort, and rich finish—without the heavy price tag.\n'
    'As a homegrown brand, every order is packed with care and love. Thank '
    'you for being part of our journey from the very beginning.';


  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);
    final story = AboutInfo.story.trim();

    return PageLayout(
      children: [
        InfoTopPhoto(
          photo: InfoPhoto.aboutTop,
          title: 'Jewellery for every side of you',
          text: 'Beautiful pieces you can wear every day, at a price you can '
              'enjoy.',
          isWide: isWide,
        ),
        // Never shown in the released app.
        if (kDebugMode)
          InfoMissingNote(
            missing: [if (story.isEmpty) 'story'],
            file: 'about_info.dart',
          ),
        // While testing, the empty part is shown so its photo can be added.
        if (story.isNotEmpty || kDebugMode)
          InfoPhotoRow(
            photo: InfoPhoto.aboutStory,
            isWide: isWide,
            photoFirst: true,
            color: AppColors.background,
            child: _Story(
              story.isEmpty ? _sampleStory : story,
              isWide: isWide,
            ),
          ),
        AboutMaterials(isWide: isWide),
        _Styles(isWide: isWide),
        _Promises(isWide: isWide),
        AboutBehind(isWide: isWide),
        AboutReviews(isWide: isWide),
        AboutTalk(isWide: isWide),
        _ShopBand(isWide: isWide),
      ],
    );
  }
}

class _Story extends StatelessWidget {
  const _Story(this.text, {required this.isWide});

  final String text;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoTitle('Our story', size: isWide ? 42 : 32),
        const SizedBox(height: 14),
        Text(text, style: TextStyle(fontSize: isWide ? 19 : 17, height: 1.6)),
        if (AboutInfo.signature.isNotEmpty) ...[
          const SizedBox(height: 22),
          const InfoTitle(AboutInfo.signature, color: infoGold, size: 21),
        ],
      ],
    );
  }
}

/// Office, party and Gen Z. Each photo opens those pieces in the shop.
class _Styles extends StatelessWidget {
  const _Styles({required this.isWide});

  /// Photo, title, text, and the collection name in the shop.
  static const _items = [
    (
      InfoPhoto.aboutOffice,
      'For the office',
      'Small, neat and light',
      'Office Wear',
    ),
    (
      InfoPhoto.aboutParty,
      'For the party',
      'Made to be noticed',
      'Party Wear',
    ),
    (
      InfoPhoto.aboutGenZ,
      'For Gen Z',
      'Mix, match and have fun',
      'Gen Z',
    ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return AboutCards(
      title: 'Made for your day',
      isWide: isWide,
      color: AppColors.background,
      cards: [for (var i = 0; i < _items.length; i++) _card(i)],
    );
  }

  Widget _card(int index) {
    final (photo, title, text, collection) = _items[index];

    return AspectRatio(
      // The same shape as the crop frame, so nothing is cut off.
      aspectRatio: photo.shape.ratio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: InfoPhotoBox(
          photo,
          overlay: DecoratedBox(
            // Dark fade so the words are readable on any photo.
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.5, 1],
                colors: [Color(0x00000000), Color(0xCC000000)],
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => openShop(ShopFilter(collection: collection)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoTitle(title, color: Colors.white, size: 24),
                      const SizedBox(height: 2),
                      Text(text, style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What every customer can expect. Keep only what you do for each order.
class _Promises extends StatelessWidget {
  const _Promises({required this.isWide});

  static const _items = [
    (
      'We tell you what it is made of',
      '1 gram gold plated, oxidised or silver. Our gold plated pieces are not '
          'solid gold. The material is written on the page of each piece.',
    ),
    (
      'We call before we send',
      'So the size and the address are right.',
    ),
    (
      'We pack it ourselves',
      'With a thank you note and a small surprise.',
    ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return Container(
        color: AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.divider),
              _promise(i),
            ],
          ],
        ),
      );
    }

    return ColoredBox(
      color: AppColors.surface,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              if (i > 0)
                const VerticalDivider(width: 1, color: AppColors.divider),
              Expanded(child: _promise(i)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _promise(int index) {
    final (title, text) = _items[index];
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 40 : 24,
        vertical: isWide ? 52 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoTitle(title, size: isWide ? 22 : 20),
          const SizedBox(height: 8),
          Text(text, style: AppTextStyles.body),
        ],
      ),
    );
  }
}

class _ShopBand extends StatelessWidget {
  const _ShopBand({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    const words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoTitle('Find your next favourite', color: Colors.white, size: 30),
        SizedBox(height: 8),
        Text(
          'Rings, bracelets, payal, mangalsutra and jhumke.',
          style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
        ),
      ],
    );
    final button = ElevatedButton(
      onPressed: () => openShop(),
      style: ElevatedButton.styleFrom(
        foregroundColor: AppColors.primary,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
      ),
      child: const Text('See the shop'),
    );

    return Container(
      width: double.infinity,
      color: infoMaroon,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 64 : 24,
        vertical: isWide ? 56 : 40,
      ),
      child: isWide
          ? Row(
              children: [
                const Expanded(child: words),
                const SizedBox(width: 24),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [words, const SizedBox(height: 24), button],
            ),
    );
  }
}