import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/price_format.dart';
import 'package:jewellery_app/utils/return_rules.dart';
import 'package:jewellery_app/utils/shop_info.dart';
import 'package:jewellery_app/views/screens/info/info_sections.dart';

class ReturnsScreen extends StatelessWidget {
  const ReturnsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return PageLayout(
      children: [
        InfoTopPhoto(
          photo: InfoPhoto.returnsTop,
          title: 'From our hands to yours',
          text: 'When your order arrives, what it costs and how to return it.',
          isWide: isWide,
        ),
        // Never shown in the released app.
        if (kDebugMode) const _MissingNote(),
        _Facts(isWide: isWide),
        _Steps(isWide: isWide),
        if (_Rules.hasAny)
          InfoPhotoRow(
            photo: InfoPhoto.returnsRules,
            isWide: isWide,
            child: const _Rules(),
          ),
        _Help(isWide: isWide),
      ],
    );
  }
}

class _MissingNote extends StatelessWidget {
  const _MissingNote();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return InfoMissingNote(
        missing: [
          if (!Get.find<BagController>().deliveryRule.value.isSet)
            'DELIVERY_FEE (server .env)',
          if (ShopInfo.deliveryTime.isEmpty) 'deliveryTime (shop_info.dart)',
          if (ReturnRules.accepted.isEmpty) 'accepted (return_rules.dart)',
          if (ReturnRules.notAccepted.isEmpty) 'notAccepted (return_rules.dart)',
          if (ShopInfo.refundRule.isEmpty) 'refundRule (shop_info.dart)',
          if (ShopInfo.whatsapp.isEmpty) 'whatsapp (shop_info.dart)',
        ],
      );
    });
  }
}

/// Delivery time, charge and return time. Only those that are filled in.
class _Facts extends StatelessWidget {
  const _Facts({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bag = Get.find<BagController>();
      final delivery = bag.deliveryRule.value;
      final returnDays = bag.returnDays.value;
      final facts = [
        if (ShopInfo.deliveryTime.isNotEmpty)
          const _Fact(
            icon: Icons.local_shipping_outlined,
            label: 'Delivery time',
            value: ShopInfo.deliveryTime,
            note: 'After we confirm your order',
          ),
        if (delivery.isSet)
          _Fact(
            icon: Icons.currency_rupee,
            label: 'Delivery charge',
            value: delivery.fee == 0 ? 'Free' : formatPrice(delivery.fee),
            note: delivery.fee == 0
                ? 'On every order'
                : delivery.freeFrom > 0
                    ? 'Free from ${formatPrice(delivery.freeFrom)}'
                    : 'For each order',
          ),
        if (returnDays > 0)
          _Fact(
            icon: Icons.keyboard_return,
            label: 'Returns',
            value: '$returnDays days',
            note: [
              'After delivery',
              if (ReturnRules.condition.isNotEmpty) ReturnRules.condition,
            ].join('. '),
          ),
      ];
      if (facts.isEmpty) return const SizedBox.shrink();

      if (!isWide) {
        return ColoredBox(
          color: AppColors.surface,
          child: Column(
            children: [for (final fact in facts) _phoneFact(context, fact)],
          ),
        );
      }
      return ColoredBox(
        color: AppColors.surface,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, fact) in facts.indexed) ...[
                if (i > 0)
                  const VerticalDivider(width: 1, color: AppColors.divider),
                Expanded(child: _wideFact(context, fact)),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _wideFact(BuildContext context, _Fact fact) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      child: Column(
        children: [
          Icon(fact.icon, size: 40, color: infoGold),
          const SizedBox(height: 12),
          Text(fact.label, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          InfoTitle(fact.value, size: 27, align: TextAlign.center),
          if (fact.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(fact.note, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }

  Widget _phoneFact(BuildContext context, _Fact fact) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Icon(fact.icon, size: 36, color: infoGold),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fact.label, style: AppTextStyles.caption),
                InfoTitle(fact.value, size: 21),
                if (fact.note.isNotEmpty) Text(fact.note),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact {
  const _Fact({
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
  });

  final IconData icon;
  final String label;
  final String value;
  final String note;
}

/// From order to door, joined by a line.
class _Steps extends StatelessWidget {
  const _Steps({required this.isWide});

  static const _steps = [
    ('You order', 'Choose cash on delivery or online'),
    ('We call you', 'To confirm the size and address'),
    ('We pack it', 'Checked, cleaned and boxed'),
    ('It reaches you', 'At your door'),
  ];
  static const _lineColor = Color(0xFFE0CF9A);

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.background,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 64 : 24,
        vertical: isWide ? 68 : 44,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              InfoTitle(
                'What happens after you order',
                size: isWide ? 34 : 28,
                align: TextAlign.center,
              ),
              SizedBox(height: isWide ? 44 : 28),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      Expanded(child: _wideStep(context, i)),
                  ],
                )
              else
                for (var i = 0; i < _steps.length; i++) _phoneStep(context, i),
            ],
          ),
        ),
      ),
    );
  }

  bool _isLast(int index) => index == _steps.length - 1;

  Widget _number(BuildContext context, int index) {
    return CircleAvatar(
      radius: 23,
      backgroundColor: AppColors.primary,
      child: InfoTitle('${index + 1}', color: Colors.white, size: 19),
    );
  }

  Widget _wideStep(BuildContext context, int index) {
    Widget line(bool visible) => Expanded(
          child: Container(
            height: 2,
            color: visible ? _lineColor : Colors.transparent,
          ),
        );

    return Column(
      children: [
        Row(
          children: [
            line(index > 0),
            const SizedBox(width: 9),
            _number(context, index),
            const SizedBox(width: 9),
            line(!_isLast(index)),
          ],
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _words(index, TextAlign.center),
        ),
      ],
    );
  }

  Widget _phoneStep(BuildContext context, int index) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              _number(context, index),
              if (!_isLast(index))
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: _lineColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: _isLast(index) ? 0 : 28),
              child: _words(index, TextAlign.start),
            ),
          ),
        ],
      ),
    );
  }

  Widget _words(int index, TextAlign align) {
    final (title, text) = _steps[index];
    return Column(
      crossAxisAlignment: align == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: align,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(text, textAlign: align, style: AppTextStyles.body),
      ],
    );
  }
}

class _Rules extends StatelessWidget {
  const _Rules();

  static bool get hasAny =>
      ReturnRules.accepted.isNotEmpty ||
      ReturnRules.notAccepted.isNotEmpty ||
      ShopInfo.returnRule.isNotEmpty ||
      ShopInfo.refundRule.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const InfoTitle('Returns made simple'),
        if (ShopInfo.returnRule.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Text(ShopInfo.returnRule, style: AppTextStyles.body),
          ),
        ..._list(
          'You can return it if',
          ReturnRules.accepted,
          Icons.check,
          const Color(0xFF2E7D32),
        ),
        ..._list(
          'We cannot take it back if',
          ReturnRules.notAccepted,
          Icons.close,
          const Color(0xFFC62828),
        ),
        if (ShopInfo.refundRule.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 18),
            child: Text(ShopInfo.refundRule, style: AppTextStyles.body),
          ),
      ],
    );
  }

  List<Widget> _list(
    String title,
    List<String> items,
    IconData icon,
    Color color,
  ) {
    if (items.isEmpty) return const [];
    return [
      const SizedBox(height: 18),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      for (final item in items)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 12),
              Expanded(child: Text(item, style: const TextStyle(fontSize: 16))),
            ],
          ),
        ),
    ];
  }
}

class _Help extends StatelessWidget {
  const _Help({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final hasWhatsapp = ShopInfo.whatsapp.isNotEmpty;
    const words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoTitle('Need to return something?', color: Colors.white, size: 30),
        SizedBox(height: 8),
        Text(
          'Send us a photo and your order number. We will help you.',
          style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
        ),
      ],
    );
    final button = ElevatedButton(
      onPressed: () => hasWhatsapp
          ? LinkService.whatsapp(
              'Hello Nila, I need help with my order. Order number: ',
            )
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