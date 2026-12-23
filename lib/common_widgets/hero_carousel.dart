import 'dart:math';
import 'package:flutter/material.dart' hide HeroController;
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/store_image.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/hero/hero_controller.dart';
import 'package:jewellery_app/models/hero_slide_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

/// Banner photo of a slide and the colours that go with it.
class _HeroBanner {
  const _HeroBanner({
    required this.image,
    required this.background,
    required this.isDark,
  });

  final String image;
  final Color background;

  /// True when the text on this banner must be light.
  final bool isDark;
}

/// One banner per slide, in slide order.
/// A photo picked by the admin is shown instead of the banner image.
const List<_HeroBanner> _banners = [
  _HeroBanner(
    image: 'assets/images/hero/hero_1.jpg',
    background: Color(0xFF331C0E),
    isDark: true,
  ),
  _HeroBanner(
    image: 'assets/images/hero/hero_2.jpg',
    background: Color(0xFFF6EBE2),
    isDark: false,
  ),
  _HeroBanner(
    image: 'assets/images/hero/hero_3.jpg',
    background: Color(0xFFEDDCCC),
    isDark: false,
  ),
];

/// Height of the carousel on a computer. The text needs at least 300.
const double _wideHeight = 320;

const Color _darkText = Color(0xFF2E1A0F);
const Color _buttonGold = Color(0xFFCB9A45);

_HeroBanner _bannerFor(int index) => _banners[index % _banners.length];

/// On desktop a picked photo gets a dark overlay, so its text is light.
/// On mobile the text sits below the photo, on the banner colour.
bool _usesLightText(int index, HeroSlide slide, bool isWide) =>
    _bannerFor(index).isDark || (isWide && slide.image != null);

class HeroCarousel extends GetView<HeroController> {
  const HeroCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);
    final count = controller.slides.value.length;

    return SizedBox(
      height: isWide ? _wideHeight : 200,
      child: Stack(
        children: [
          PageView.builder(
            controller: controller.pageController,
            itemCount: count,
            onPageChanged: controller.onPageChanged,
            itemBuilder: (_, index) =>
                _HeroSlideView(index: index, isWide: isWide),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 20,
            child: Obx(
              () {
                final current = controller.currentIndex.value;
                final slides = controller.slides.value;
                final onDark = current < slides.length &&
                    _usesLightText(current, slides[current], isWide);

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(count, (i) {
                    final active = current == i;
                    return GestureDetector(
                      onTap: () => controller.goTo(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? _buttonGold
                              : (onDark ? Colors.white38 : Colors.black26),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
          if (isWide) ...[
            Positioned(
              left: 24,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: controller.previous,
                  icon: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
                  style: IconButton.styleFrom(backgroundColor: Colors.black45),
                ),
              ),
            ),
            Positioned(
              right: 24,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: controller.next,
                  icon: const Icon(Icons.chevron_right, color: Colors.white, size: 28),
                  style: IconButton.styleFrom(backgroundColor: Colors.black45),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroSlideView extends StatelessWidget {
  const _HeroSlideView({required this.index, required this.isWide});

  final int index;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<HeroController>();
    final auth = Get.find<AuthController>();

    return Obx(() {
      final slide = store.slides.value[index];
      final banner = _bannerFor(index);
      final lightText = _usesLightText(index, slide, isWide);

      final photo = _SlidePhoto(slide: slide, banner: banner, isWide: isWide);
      final text = _SlideText(
        slide: slide,
        isWide: isWide,
        lightText: lightText,
      );

      final hasOwnPhoto = slide.image != null;

      return ColoredBox(
        color: isWide && hasOwnPhoto
            ? _bannerFor(0).background
            : banner.background,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isWide) ...[
              photo,
              _TextOverlay(
                color: lightText ? _bannerFor(0).background : banner.background,
                isStrong: hasOwnPhoto,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: 0.52,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 112),
                    child: text,
                  ),
                ),
              ),
            ] else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: photo),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 48),
                    child: text,
                  ),
                ],
              ),
            if (auth.isAdmin)
              Positioned(
                top: 12,
                right: 12,
                child: _PhotoButton(onPressed: () => store.pickImage(index)),
              ),
          ],
        ),
      );
    });
  }
}

class _SlidePhoto extends StatelessWidget {
  const _SlidePhoto({
    required this.slide,
    required this.banner,
    required this.isWide,
  });

  final HeroSlide slide;
  final _HeroBanner banner;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return StoreImage(
      url: slide.imageUrl,
      alignment: const Alignment(0.9, 0),
      wholeOnRight: isWide,
      fallback: Image.asset(
        banner.image,
        fit: BoxFit.cover,
        // The jewellery is right of centre, so keep that part when cropping.
        alignment: Alignment(isWide ? 0.4 : 0.5, 0),
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.diamond_outlined, size: 120, color: AppColors.gold),
        ),
      ),
    );
  }
}

/// Fades the left side of the photo so the text stays readable.
class _TextOverlay extends StatelessWidget {
  const _TextOverlay({required this.color, required this.isStrong});

  final Color color;

  /// Hides the place where the admin's photo starts.
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    // Where a cropped photo starts, as a part of the screen width.
    final width = MediaQuery.of(context).size.width;
    final start =
        (1 - _wideHeight * PhotoShape.hero.ratio / width).clamp(0.1, 0.6);

    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withAlpha(isStrong ? 255 : 217),
              color.withAlpha(217),
              color.withAlpha(0),
            ],
            stops: isStrong
                ? [start, max(0.25, start + 0.1), max(0.5, start + 0.3)]
                : const [0, 0.25, 0.6],
          ),
        ),
      ),
    );
  }
}

class _SlideText extends StatelessWidget {
  const _SlideText({
    required this.slide,
    required this.isWide,
    required this.lightText,
  });

  final HeroSlide slide;
  final bool isWide;
  final bool lightText;

  @override
  Widget build(BuildContext context) {
    final align = isWide ? TextAlign.left : TextAlign.center;
    final titleColor = lightText ? Colors.white : _darkText;

    return Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          slide.eyebrow,
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: lightText ? _buttonGold : const Color(0xFF8A6116),
            letterSpacing: 2.5,
            fontSize: isWide ? 16 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          slide.title,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: titleColor,
                fontSize: isWide ? 42 : 34,
                height: 1.15,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          slide.subtitle,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: titleColor.withAlpha(204),
            fontSize: isWide ? 17 : 15,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: () => navigateTo(Routes.shopScreen),
          style: ElevatedButton.styleFrom(
            backgroundColor: _buttonGold,
            foregroundColor: _darkText,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('SHOP COLLECTION'),
              SizedBox(width: 12),
              Icon(Icons.arrow_forward, size: 18),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.photo_camera_outlined, size: 16),
      label: const Text('Photo', style: TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}