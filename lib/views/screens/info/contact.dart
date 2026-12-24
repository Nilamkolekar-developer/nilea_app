import 'package:flutter/foundation.dart';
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

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return PageLayout(
      children: [
        InfoTopPhoto(
          photo: InfoPhoto.contactTop,
          title: 'We are happy to help',
          text: 'Ask us about a piece, a size or your order.',
          isWide: isWide,
        ),
        // Never shown in the released app.
        if (kDebugMode)
          InfoMissingNote(
            missing: [
              if (ShopInfo.whatsapp.isEmpty) 'whatsapp',
              if (ShopInfo.phone.isEmpty) 'phone',
              if (ShopInfo.email.isEmpty) 'email',
              if (ShopInfo.instagram.isEmpty) 'instagram',
              if (ShopInfo.address.isEmpty) 'address',
              if (ShopInfo.timings.isEmpty) 'timings',
            ],
            file: 'shop_info.dart',
          ),
        _Ways(isWide: isWide),
        _Questions(isWide: isWide),
        if (ShopInfo.address.isNotEmpty)
          InfoPhotoRow(
            photo: InfoPhoto.contactShop,
            isWide: isWide,
            child: const _Visit(),
          ),
      ],
    );
  }
}

class _Way {
  const _Way({
    required this.icon,
    required this.label,
    required this.value,
    required this.action,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String action;
  final VoidCallback onTap;
}

/// WhatsApp, phone, email and Instagram. Only those that are filled in.
class _Ways extends StatelessWidget {
  const _Ways({required this.isWide});

  static final _ways = [
    if (ShopInfo.whatsapp.isNotEmpty)
      const _Way(
        icon: Icons.chat_bubble_outline,
        label: 'WhatsApp',
        value: ShopInfo.whatsapp,
        action: 'Send a message',
        onTap: LinkService.whatsapp,
      ),
    if (ShopInfo.phone.isNotEmpty)
      const _Way(
        icon: Icons.phone_outlined,
        label: 'Phone',
        value: ShopInfo.phone,
        action: 'Call us',
        onTap: LinkService.call,
      ),
    if (ShopInfo.email.isNotEmpty)
      const _Way(
        icon: Icons.mail_outline,
        label: 'Email',
        value: ShopInfo.email,
        action: 'Write to us',
        onTap: LinkService.email,
      ),
    if (ShopInfo.instagram.isNotEmpty)
      const _Way(
        icon: Icons.photo_camera_outlined,
        label: 'Instagram',
        value: '@${ShopInfo.instagram}',
        action: 'See our posts',
        onTap: LinkService.instagram,
      ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    if (_ways.isEmpty) return const SizedBox.shrink();

    return Material(
      color: AppColors.surface,
      child: isWide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, way) in _ways.indexed) ...[
                    if (i > 0)
                      const VerticalDivider(width: 1, color: AppColors.divider),
                    Expanded(child: _wideWay(way)),
                  ],
                ],
              ),
            )
          : Column(children: [for (final way in _ways) _phoneWay(way)]),
    );
  }

  Widget _action(_Way way) {
    return Text(
      way.action,
      style: const TextStyle(
        color: infoGold,
        decoration: TextDecoration.underline,
        decorationColor: infoGold,
      ),
    );
  }

  Widget _wideWay(_Way way) {
    return InkWell(
      onTap: way.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 42),
        child: Column(
          children: [
            Icon(way.icon, size: 38, color: infoGold),
            const SizedBox(height: 12),
            Text(way.label, style: AppTextStyles.caption),
            const SizedBox(height: 4),
            // A long email gets smaller instead of breaking.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: InfoTitle(way.value, size: 22),
            ),
            const SizedBox(height: 6),
            _action(way),
          ],
        ),
      ),
    );
  }

  Widget _phoneWay(_Way way) {
    return InkWell(
      onTap: way.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            Icon(way.icon, size: 34, color: infoGold),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(way.label, style: AppTextStyles.caption),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: InfoTitle(way.value, size: 20),
                  ),
                  _action(way),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Answers that open when tapped.
class _Questions extends StatelessWidget {
  const _Questions({required this.isWide});

  /// Question, answer, and the page with more about it.
  static const _items = [
    (
      'How do I know my order is placed?',
      'You see an order number right after you order. The status is always on '
          'the My Orders page.',
      ('My Orders', Routes.myOrdersScreen),
    ),
    (
      'Can I change or cancel my order?',
      'You can cancel it on the My Orders page until we send it. To change '
          'something, message us with your order number.',
      ('My Orders', Routes.myOrdersScreen),
    ),
    (
      'How do I find my ring size?',
      'Wrap a thin strip of paper around your finger and mark where it meets. '
          'Measure it in millimetres and tell us. We will help you choose the '
          'size.',
      null,
    ),
    (
      'How do I return a piece?',
      'Open My Orders and tap Return on a delivered order. Our rules are on '
          'the Delivery and Returns page.',
      ('Delivery and Returns', Routes.returnsScreen),
    ),
    (
      'How do I look after my jewellery?',
      'Wear it last, keep it dry and store it in a closed pouch.',
      ('Care and Packaging', Routes.careScreen),
    ),
  ];

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    const line = Border(bottom: BorderSide(color: AppColors.divider));

    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: isWide ? 68 : 44,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoTitle(
                'Common questions',
                size: isWide ? 34 : 28,
                align: TextAlign.center,
              ),
              SizedBox(height: isWide ? 36 : 20),
              for (final (question, answer, link) in _items)
                ExpansionTile(
                  title: Text(
                    question,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  shape: line,
                  collapsedShape: line,
                  expandedAlignment: Alignment.centerLeft,
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(answer, style: AppTextStyles.body),
                    if (link != null)
                      TextButton(
                        onPressed: () => navigateTo(link.$2),
                        child: Text(link.$1),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Visit extends StatelessWidget {
  const _Visit();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InfoTitle('Visit us'),
        const SizedBox(height: 14),
        const Text(
          ShopInfo.address,
          style: TextStyle(fontSize: 17, height: 1.5),
        ),
        if (ShopInfo.timings.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text(ShopInfo.timings, style: AppTextStyles.body),
        ],
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: LinkService.map,
          icon: const Icon(Icons.location_on_outlined, size: 18),
          label: const Text('Open in Maps'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
          ),
        ),
      ],
    );
  }
}