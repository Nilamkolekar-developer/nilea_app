import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/views/screens/info/info_sections.dart';

/// Care tips, packaging and the gift in the box, shown with large photos.
class CareScreen extends StatelessWidget {
  const CareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return PageLayout(
      children: [
        InfoTopPhoto(
          photo: InfoPhoto.careTop,
          title: 'Made to shine, packed with love',
          text: 'How to care for your piece, and how we send it to you.',
          isWide: isWide,
        ),
        InfoPhotoRow(
          photo: InfoPhoto.careTips,
          isWide: isWide,
          photoFirst: true,
          color: AppColors.background,
          child: const _CareTips(),
        ),
        _PackingSteps(isWide: isWide),
        InfoPhotoRow(
          photo: InfoPhoto.careGift,
          isWide: isWide,
          color: infoMaroon,
          child: const _GiftText(),
        ),
        const _Materials(),
      ],
    );
  }
}

class _CareTips extends StatelessWidget {
  const _CareTips();

  static const _tips = [
    ('Wear it last', 'After perfume, cream and make-up'),
    ('Keep it dry', 'Take it off to bathe, swim or sleep'),
    ('Wipe it', 'With a soft, dry cloth'),
    ('Store it closed', 'One piece in each pouch'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const InfoTitle('Keep it shining'),
        const SizedBox(height: 12),
        for (final (title, text) in _tips)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(text, style: AppTextStyles.body),
              ],
            ),
          ),
      ],
    );
  }
}

class _PackingSteps extends StatelessWidget {
  const _PackingSteps({required this.isWide});

  static const _steps = [
    ('Checked', 'Stones, hooks and finish'),
    ('Cleaned', 'With a soft, dry cloth'),
    ('Protected', 'In a small closed pouch'),
    ('Boxed', 'With soft paper and a thank you note'),
    ('Sent safely', 'In a strong, padded packet'),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 64 : 24,
        vertical: isWide ? 72 : 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InfoTitle('How we pack your order', align: TextAlign.center),
              const SizedBox(height: 36),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _steps.length; i++) ...[
                      if (i > 0) const SizedBox(width: 28),
                      Expanded(child: _step(context, i)),
                    ],
                  ],
                )
              else
                for (var i = 0; i < _steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _step(context, i),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _step(BuildContext context, int index) {
    final (title, text) = _steps[index];
    final number = Text(
      '${index + 1}',
      style: Theme.of(context)
          .textTheme
          .headlineMedium
          ?.copyWith(color: infoGold, fontSize: 26),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Text(text, style: AppTextStyles.body),
      ],
    );

    return Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
      ),
      child: isWide
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [number, const SizedBox(height: 4), words],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 40, child: number),
                Expanded(child: words),
              ],
            ),
    );
  }
}

class _GiftText extends StatelessWidget {
  const _GiftText();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoTitle('A little gift from us', color: Colors.white),
        SizedBox(height: 14),
        Text(
          'We choose a small surprise ourselves and put it in your box. '
          'It is our way of saying thank you.',
          style: TextStyle(color: Colors.white, fontSize: 17, height: 1.6),
        ),
      ],
    );
  }
}

/// Extra care for each material. Opens when tapped.
class _Materials extends StatelessWidget {
  const _Materials();

  static const _items = [
    (
      '1 gram gold plated',
      'The gold is a thin layer on top. Do not rub it hard and do not use '
          'polish. The layer slowly wears off with use, which is normal.',
    ),
    (
      'Oxidised',
      'The dark colour is part of the design. Do not use silver polish or '
          'soap, because they can remove it.',
    ),
    (
      'Silver',
      'Silver can turn dark over time. Clean it gently with a silver '
          'polishing cloth.',
    ),
    (
      'Sensitive skin',
      'Some metals can cause itching. If that happens, stop wearing the '
          'piece.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InfoTitle('Care for your material', align: TextAlign.center),
              const SizedBox(height: 24),
              for (final (title, text) in _items)
                ExpansionTile(
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  shape: const Border(
                    bottom: BorderSide(color: AppColors.divider),
                  ),
                  collapsedShape: const Border(
                    bottom: BorderSide(color: AppColors.divider),
                  ),
                  expandedAlignment: Alignment.centerLeft,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  children: [Text(text, style: AppTextStyles.body)],
                ),
            ],
          ),
        ),
      ),
    );
  }
}