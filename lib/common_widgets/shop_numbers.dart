import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/review/review_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/app_constants.dart';

/// Real numbers of the shop. They count up when the customer scrolls to them.
class ShopNumbers extends StatefulWidget {
  const ShopNumbers({super.key});

  /// Write your real number here. It is shown with a "+", such as "100+".
  static const _customers = 100;

  @override
  State<ShopNumbers> createState() => _ShopNumbersState();
}

class _ShopNumbersState extends State<ShopNumbers> {
  ScrollPosition? _scroll;
  bool _isSeen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_check);
    _scroll = null;
    if (_isSeen) return;
    _scroll = Scrollable.maybeOf(context)?.position;
    _scroll?.addListener(_check);
  }

  @override
  void dispose() {
    _scroll?.removeListener(_check);
    super.dispose();
  }

  /// Starts the numbers once, when the section comes on the screen.
  void _check() {
    if (_isSeen || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.of(context).size.height * 0.85) return;

    _scroll?.removeListener(_check);
    _scroll = null;
    setState(() => _isSeen = true);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);
    final products = Get.find<ProductController>();
    final reviews = Get.find<ReviewController>();

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2B0A10), Color(0xFF5A3A3C), Color(0xFF2B0A10)],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: isWide ? 48 : 36),
      child: Column(
        children: [
          // Text(
          //   'Nila in numbers',
          //   textAlign: TextAlign.center,
          //   style: Theme.of(context)
          //       .textTheme
          //       .headlineMedium
          //       ?.copyWith(color: Colors.white, fontSize: isWide ? 32 : 26),
          // ),
          //SizedBox(height: isWide ? 32 : 24),
          Obx(() {
            // The last two update by themselves.
            final reviewCount = reviews.reviews.length;
            final numbers = [
              _number(ShopNumbers._customers, 'Happy customers', after: '+'),
              _number(products.products.length, 'Designs to choose from'),
              if (reviewCount > 0)
                _number(
                  reviews.average,
                  reviewCount == 1
                      ? 'Stars, from 1 review'
                      : 'Stars, from $reviewCount reviews',
                  decimals: 1,
                ),
            ];
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: isWide ? 40 : 24,
              runSpacing: 28,
              children: [
                for (final number in numbers)
                  SizedBox(width: isWide ? 260 : 140, child: number),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _number(
    num value,
    String label, {
    String after = '',
    int decimals = 0,
  }) {
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: _isSeen ? value.toDouble() : 0),
          duration: const Duration(milliseconds: 1800),
          curve: Curves.easeOutCubic,
          builder: (_, now, __) => Text(
            '${now.toStringAsFixed(decimals)}$after',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFFE3C36A),
                  fontSize: 52,
                  height: 1.1,
                  // All digits get the same height and width.
                  fontFeatures: const [
                    FontFeature.liningFigures(),
                    FontFeature.tabularFigures(),
                  ],
                ),
          ),
        ),
        const SizedBox(height: 10),
        Container(width: 36, height: 2, color: AppColors.gold),
        const SizedBox(height: 10),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
      ],
    );
  }
}