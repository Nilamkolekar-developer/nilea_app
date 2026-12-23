import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/category/category_controller.dart';
import 'package:jewellery_app/logic/controller/review/review_controller.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/shop_info.dart';
import 'package:jewellery_app/views/screens/info/info_sections.dart';

/// A title with cards: next to each other on a computer, below each other on
/// a phone.
class AboutCards extends StatelessWidget {
  const AboutCards({
    super.key,
    required this.title,
    required this.isWide,
    required this.color,
    required this.cards,
  });

  final String title;
  final bool isWide;
  final Color color;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: color,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 64 : 24,
        vertical: isWide ? 48 : 40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoTitle(
                title,
                size: isWide ? 34 : 28,
                align: TextAlign.center,
              ),
              SizedBox(height: isWide ? 28 : 22),
              if (isWide) _row() else _column(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row() {
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, card) in cards.indexed) ...[
            if (i > 0) const SizedBox(width: 24),
            // One or two cards stay as large as three would be.
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 384),
                child: card,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _column() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed) ...[
          if (i > 0) const SizedBox(height: 24),
          card,
        ],
      ],
    );
  }
}

/// Photo with a title and text below it.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.photo,
    required this.title,
    required this.text,
    this.onTap,
  });

  final InfoPhoto photo;
  final String title;
  final String text;

  /// Shows a "See the pieces" button if it is set.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: photo.shape.ratio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: InfoPhotoBox(photo),
          ),
        ),
        const SizedBox(height: 16),
        InfoTitle(title, size: 22),
        const SizedBox(height: 6),
        Text(text, style: AppTextStyles.body),
        if (onTap != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: infoGold,
              padding: EdgeInsets.zero,
            ),
            child: const Text('See the pieces'),
          ),
      ],
    );
  }
}

/// What the jewellery is made of.
class AboutMaterials extends StatelessWidget {
  const AboutMaterials({super.key, required this.isWide});

  /// Photo, collection name in the shop, title and text.
  static const _items = [
    (
      InfoPhoto.materialGold,
      '1 Gram Gold',
      '1 gram gold plated',
      'A thin layer of gold over another metal. It has the look of gold at a '
          'smaller price, but it is not solid gold.',
    ),
    (
      InfoPhoto.materialOxidised,
      'Oxidised',
      'Oxidised',
      'Metal with a dark, antique look. The dark colour is part of the '
          'design.',
    ),
    (
      InfoPhoto.materialSilver,
      'Silver',
      'Silver',
      'Light, bright and simple. Silver can turn dark with time, and a soft '
          'silver cloth makes it shine again.',
    ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return AboutCards(
      title: 'Know your jewellery',
      isWide: isWide,
      color: AppColors.surface,
      cards: [
        for (final (photo, collection, title, text) in _items)
          _PhotoCard(
            photo: photo,
            title: title,
            text: text,
            onTap: () => openShop(ShopFilter(collection: collection)),
          ),
      ],
    );
  }
}

/// Real photos of the work. Customers see only photos that the admin added,
/// never the samples.
class AboutBehind extends StatelessWidget {
  const AboutBehind({super.key, required this.isWide});

  static const _items = [
    (
      InfoPhoto.behindChoose,
      'We choose',
      'We look at each design before it comes to the shop.',
    ),
    (
      InfoPhoto.behindPack,
      'We pack',
      'We check your piece, clean it and put it in its box.',
    ),
    (
      InfoPhoto.behindNote,
      'We say thank you',
      'We put a thank you note in the box for you.',
    ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<CategoryController>();
    final auth = Get.find<AuthController>();

    return Obx(() {
      final showSamples = auth.isAdmin || kDebugMode;
      final cards = [
        for (final (photo, title, text) in _items)
          if (store.carePhotoUrl(photo.index) != null)
            _PhotoCard(photo: photo, title: title, text: text)
          else if (showSamples)
            _PhotoCard(photo: photo, title: '$title (sample photo)', text: text),
      ];
      if (cards.isEmpty) return const SizedBox.shrink();

      return AboutCards(
        title: 'Behind Nila',
        isWide: isWide,
        color: AppColors.background,
        cards: cards,
      );
    });
  }
}

/// The newest approved reviews. Hidden from customers until there is one.
class AboutReviews extends StatelessWidget {
  const AboutReviews({super.key, required this.isWide});

  static const _count = 3;

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReviewController>();

    return Obx(() {
      final reviews = controller.reviews.take(_count).toList();
      if (reviews.isEmpty && !kDebugMode) return const SizedBox.shrink();

      return AboutCards(
        title: 'What customers say',
        isWide: isWide,
        color: AppColors.surface,
        cards: [
          for (final review in reviews)
            _ReviewCard(
              rating: review.rating,
              text: review.text,
              name: review.city.isEmpty
                  ? review.name
                  : '${review.name}, ${review.city}',
            ),
          // Shows the look while testing. Never shown in the released app.
          if (reviews.isEmpty)
            for (var i = 0; i < _count; i++)
              const _ReviewCard(
                rating: 5,
                text: 'Sample only. A review shows here after you approve it.',
                name: 'Customer name, city',
              ),
        ],
      );
    });
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.rating,
    required this.text,
    required this.name,
  });

  final int rating;
  final String text;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: '$rating of 5 stars',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var star = 1; star <= 5; star++)
                  Icon(
                    star <= rating ? Icons.star : Icons.star_border,
                    size: 20,
                    color: AppColors.gold,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 14),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// WhatsApp and Instagram. Only those that are filled in.
class AboutTalk extends StatelessWidget {
  const AboutTalk({super.key, required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final buttons = [
      if (ShopInfo.whatsapp.isNotEmpty)
        _button(
          Icons.chat_bubble_outline,
          'WhatsApp',
          () => LinkService.whatsapp('Hello Nila, I have a question.'),
        ),
      if (ShopInfo.instagram.isNotEmpty)
        _button(
          Icons.photo_camera_outlined,
          'Instagram',
          LinkService.instagram,
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: isWide ? 48 : 40),
      child: Column(
        children: [
          InfoTitle(
            'Talk to us',
            size: isWide ? 34 : 28,
            align: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Not sure about a size or a design? Send us a message.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 14,
            children: buttons,
          ),
        ],
      ),
    );
  }

  Widget _button(IconData icon, String label, VoidCallback onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.gold),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      ),
    );
  }
}