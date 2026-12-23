import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/bridal_banner.dart';
import 'package:jewellery_app/common_widgets/category_section.dart';
import 'package:jewellery_app/common_widgets/collection_section.dart';
import 'package:jewellery_app/common_widgets/customer_reviews.dart';
import 'package:jewellery_app/common_widgets/hero_carousel.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/price_section.dart';
import 'package:jewellery_app/common_widgets/product_section.dart';
import 'package:jewellery_app/common_widgets/shop_numbers.dart';
import 'package:jewellery_app/logic/controller/home/home_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageLayout(
      children: [
        HeroCarousel(),
        CategorySection(),
        PriceSection(),
        NewArrivals(),
        CollectionSection(),
        BridalBanner(),
        Bestsellers(),
        ShopNumbers(),
        CustomerReviews(),
        _TrustStrip(),
      ],
    );
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  static const _items = [
    (
      Icons.style_outlined,
      'A Style for Every Day',
      'Office, party and Gen Z looks'
    ),
    (
      Icons.payments_outlined,
      'Cash on Delivery',
      'Pay when you receive your order'
    ),
    (
      Icons.phone_in_talk_outlined,
      'We Call to Confirm',
      'Before we send your order'
    ),
    (
      Icons.water_drop_outlined,
      'Keep the Shine',
      'Keep away from water and perfume'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.goldLight,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Wrap(
        spacing: 48,
        runSpacing: 32,
        alignment: WrapAlignment.center,
        children: _items
            .map(
              (i) => SizedBox(
                width: 220,
                child: Column(
                  children: [
                    Icon(i.$1, size: 36, color: AppColors.gold),
                    const SizedBox(height: 12),
                    Text(i.$2,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      i.$3,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
