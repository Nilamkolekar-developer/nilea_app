import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/models/coupon_model.dart';
import 'package:jewellery_app/models/rewards_model.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/price_format.dart';

/// Lets the customer type a coupon or tap one of the offers.
class CouponBox extends StatefulWidget {
  const CouponBox({super.key});

  @override
  State<CouponBox> createState() => _CouponBoxState();
}

class _CouponBoxState extends State<CouponBox> {
  static const _green = Color(0xFF2E7D32);

  final _bag = Get.find<BagController>();
  final _code = TextEditingController();
  bool _checking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _bag.loadRewards();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _apply(String code) async {
    if (_checking || code.trim().isEmpty) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    final error = await _bag.applyCoupon(code);
    if (!mounted) return;
    setState(() {
      _checking = false;
      _error = error;
    });
    if (error == null) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final coupon = _bag.coupon.value;
      final rewards = _bag.rewards.value;
      final offers = [...?rewards?.available, ..._bag.offers];
      final itemsTotal = _bag.itemsTotal;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Coupons and offers',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          if (coupon != null)
            _applied(coupon, itemsTotal)
          else ...[
            if (offers.isNotEmpty) ...[
              Text(
                offers.length == 1
                    ? '1 coupon available'
                    : '${offers.length} coupons available',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 8),
              for (final offer in offers) _offer(offer, itemsTotal),
              const SizedBox(height: 4),
            ],
            TextField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: _apply,
              decoration: InputDecoration(
                hintText:
                    offers.isEmpty ? 'Coupon code' : 'Or type a coupon code',
                errorText: _error,
                errorMaxLines: 3,
                isDense: true,
                border: const OutlineInputBorder(),
                suffixIcon: TextButton(
                  onPressed: _checking ? null : () => _apply(_code.text),
                  child: Text(_checking ? 'WAIT...' : 'APPLY'),
                ),
              ),
            ),
          ],
          if (rewards != null) ..._nextReward(rewards),
        ],
      );
    });
  }

  /// How to get the first order offer, or the next loyalty offer.
  List<Widget> _nextReward(RewardsModel rewards) {
    final auth = Get.find<AuthController>();
    if (!auth.isLoggedIn) {
      if (rewards.firstPercent == 0) return const [];
      return [
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: openLogin,
          icon: const Icon(Icons.card_giftcard, size: 18),
          label: Text(
            'Sign in and get ${rewards.firstPercent}% off your first order',
          ),
        ),
      ];
    }
    if (auth.isAdmin || !rewards.hasLoyalty) return const [];
    return [
      const SizedBox(height: 14),
      Text(
        '${rewards.progress} of ${rewards.every} orders completed. '
        'Then you get ${rewards.percent}% off one order.',
        style: AppTextStyles.caption,
      ),
      const SizedBox(height: 6),
      LinearProgressIndicator(
        value: rewards.progress / rewards.every,
        minHeight: 6,
        color: AppColors.gold,
        backgroundColor: AppColors.divider,
      ),
    ];
  }

  Widget _applied(CouponModel coupon, int itemsTotal) {
    final works = coupon.isEnoughFor(itemsTotal);
    final color = works ? _green : const Color(0xFFC62828);
    final missing = formatPrice(coupon.minTotal - itemsTotal);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            works ? Icons.check_circle : Icons.info_outline,
            size: 20,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              works
                  ? '${coupon.code} is applied\n'
                      '${coupon.title}'
                      '${coupon.note.isEmpty ? '' : '\n${coupon.note}'}'
                  : itemsTotal == 0
                      ? '${coupon.code}: choose a piece first'
                      : 'Add $missing more to use ${coupon.code}',
              style: TextStyle(color: color, height: 1.4),
            ),
          ),
          TextButton(
            onPressed: _bag.removeCoupon,
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  Widget _offer(CouponModel offer, int itemsTotal) {
    final works = offer.isEnoughFor(itemsTotal);
    final rules = offer.rules;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.code,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(offer.title),
                if (rules.isNotEmpty) Text(rules, style: AppTextStyles.caption),
                if (!works && itemsTotal > 0)
                  Text(
                    'Add ${formatPrice(offer.minTotal - itemsTotal)} more '
                    'to use it',
                    style: const TextStyle(
                      color: Color(0xFFC62828),
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed:
                works && !_checking ? () => _apply(offer.code) : null,
            child: const Text('APPLY'),
          ),
        ],
      ),
    );
  }
}