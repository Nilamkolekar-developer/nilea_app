import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/shop_info.dart';
import 'package:jewellery_app/views/screens/info/info_sections.dart';

/// What the shop saves about a customer and why. Keep it the same as what the
/// app and the server really do.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  /// Change this date each time you change the text.
  static const _updated = '23 December 2026';

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return PageLayout(
      children: [
        InfoTopPhoto(
          photo: InfoPhoto.privacyTop,
          title: 'Your details, and how we use them',
          text: 'Our privacy policy in simple words. Updated on $_updated.',
          isWide: isWide,
        ),
        _InShort(isWide: isWide),
        _Details(isWide: isWide),
        _Ask(isWide: isWide),
      ],
    );
  }
}

/// The four most important points.
class _InShort extends StatelessWidget {
  const _InShort({required this.isWide});

  static const _points = [
    (
      Icons.lock_outline,
      'We do not sell your details',
      'We use them for your order and your account.',
    ),
    (
      Icons.credit_card_off_outlined,
      'We do not save card details',
      'Never send us your card number, PIN or OTP.',
    ),
    (
      Icons.location_on_outlined,
      'Location only if you choose',
      'You can always type your address.',
    ),
    (
      Icons.delete_outline,
      'You can ask us to delete',
      'Send us a message and we will help.',
    ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return ColoredBox(
        color: AppColors.surface,
        child: Column(
          children: [
            for (final (icon, title, text) in _points)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.divider)),
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 34, color: infoGold),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InfoTitle(title, size: 19),
                          const SizedBox(height: 2),
                          Text(text, style: AppTextStyles.body),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, (icon, title, text)) in _points.indexed) ...[
                if (i > 0) const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    children: [
                      Icon(icon, size: 38, color: infoGold),
                      const SizedBox(height: 12),
                      InfoTitle(title, size: 20, align: TextAlign.center),
                      const SizedBox(height: 6),
                      Text(
                        text,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The full policy: the topic on the left, the points on the right.
class _Details extends StatelessWidget {
  const _Details({required this.isWide});

  static const _topics = [
    (
      'When you order',
      [
        'We save your name, mobile number and address, the pieces and sizes '
            'you choose, how you want to pay, and any note you write.',
        'We use these to confirm your order, deliver it and help you later.',
      ],
    ),
    (
      'When you create an account',
      [
        'We save your name and email.',
        'Your password is saved in a protected form. We cannot read it.',
      ],
    ),
    (
      'When you pay',
      [
        'You can pay cash on delivery, or online with a payment link that we '
            'send you.',
        'You type your payment details on the page of the payment company, '
            'not in our shop.',
      ],
    ),
    (
      'Your location',
      [
        'We use it only if you tap "Use my current location".',
        'It is sent to OpenStreetMap to find your address, and saved with '
            'your order to help the delivery.',
      ],
    ),
    (
      'When you write a review',
      [
        'Your name, city, stars and words are shown in the shop after we '
            'approve them.',
      ],
    ),
    (
      'On your phone or computer',
      [
        'Your bag, wishlist, login and last delivery address are kept on your '
            'device, so you do not have to add them again.',
        'On a shared device, sign out when you are done. You can remove the '
            'saved address on the order page.',
      ],
    ),
    (
      'Who else gets your details',
      [
        'The delivery company gets your name, mobile number and address.',
        'The payment company gets what it needs if you pay online.',
        'The letters (fonts) of this site come from Google, so Google can see '
            'the internet address of your device.',
        'We may have to share details if the law asks us to.',
      ],
    ),
    (
      'How long we keep them',
      [
        'We keep your details as long as we need them for your order, returns '
            'and our accounts, or as long as the law asks.',
      ],
    ),
    (
      'Your choices',
      [
        'You can ask us to show, correct or delete your details.',
        'We may need to keep some order records if the law asks for them.',
        'If you are not happy with our answer, tell us and we will look at it '
            'again.',
      ],
    ),
    (
      'If you are under 18',
      ['Please ask a parent or guardian to order for you.'],
    ),
    (
      'If this page changes',
      ['We will write the new date at the top of this page.'],
    ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 64 : 24,
        vertical: isWide ? 32 : 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (title, points)) in _topics.indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.divider),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: _topic(title, points),
                ),
              ],
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => navigateTo(Routes.returnsScreen),
                  style: TextButton.styleFrom(
                    foregroundColor: infoGold,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('See our delivery and return rules'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topic(String title, List<String> points) {
    final heading = InfoTitle(title, size: isWide ? 24 : 21);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, point) in points.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          Text(point, style: const TextStyle(fontSize: 16, height: 1.55)),
        ],
      ],
    );

    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, const SizedBox(height: 10), words],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: heading),
        const SizedBox(width: 40),
        Expanded(flex: 4, child: words),
      ],
    );
  }
}

class _Ask extends StatelessWidget {
  const _Ask({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final hasWhatsapp = ShopInfo.whatsapp.isNotEmpty;
    const words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoTitle(
          'Questions about your details?',
          color: Colors.white,
          size: 30,
        ),
        SizedBox(height: 8),
        Text(
          'Ask us to show, correct or delete them.',
          style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
        ),
        if (ShopInfo.email != '')
          SelectableText(
            ShopInfo.email,
            style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
          ),
      ],
    );
    final button = ElevatedButton(
      onPressed: () => hasWhatsapp
          ? LinkService.whatsapp('Hello Nila, I have a question about my '
              'details.')
          : navigateTo(Routes.contactScreen),
      style: ElevatedButton.styleFrom(
        foregroundColor: AppColors.primary,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
      ),
      child: Text(hasWhatsapp ? 'Message us on WhatsApp' : 'Contact us'),
    );

    return Container(
      width: double.infinity,
      color: infoMaroon,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 64 : 24,
        vertical: isWide ? 48 : 40,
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