import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/store_image.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/category/category_controller.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/app_constants.dart';

/// Bridal text and button with sliding bridal photos.
class BridalBanner extends StatelessWidget {
  const BridalBanner({super.key});

  static const _collection = 'Party Wear';
  static const _maroon = Color(0xFF2B0A10);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = AppConstants.isDesktop(width);

    final text = _BannerText(
      isWide: isWide,
      onPressed: () => openShop(const ShopFilter(collection: _collection)),
    );
    // Smaller screens show two photos, so they stay large enough.
    final photos = _BridalSlider(
      key: ValueKey(width >= 1200),
      perView: width >= 1200 ? 3 : 2,
      gap: isWide ? 20 : 12,
    );

    return Container(
      width: double.infinity,
      color: _maroon,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 64 : 16,
        vertical: isWide ? 56 : 40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1360),
          child: isWide
              ? Row(
                  children: [
                    Expanded(flex: 2, child: text),
                    const SizedBox(width: 48),
                    Expanded(flex: 3, child: photos),
                  ],
                )
              : Column(
                  children: [photos, const SizedBox(height: 32), text],
                ),
        ),
      ),
    );
  }
}

/// Shows [perView] photos and moves one photo at a time, without an end.
class _BridalSlider extends StatefulWidget {
  const _BridalSlider({super.key, required this.perView, required this.gap});

  final int perView;
  final double gap;

  @override
  State<_BridalSlider> createState() => _BridalSliderState();
}

class _BridalSliderState extends State<_BridalSlider> {
  static const _count = CategoryController.bridalPhotoCount;
  static const _moveTime = Duration(milliseconds: 600);

  final _auth = Get.find<AuthController>();

  // Starts far from zero, so the previous button always works.
  late final _pages = PageController(
    viewportFraction: 1 / widget.perView,
    initialPage: _count * 1000,
  );
  Timer? _timer;
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  /// Stays still for the admin, who needs time to use the Photo buttons.
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_hovering && !_auth.isAdmin) _next();
    });
  }

  void _next() {
    if (!_pages.hasClients) return;
    _pages.nextPage(duration: _moveTime, curve: Curves.easeInOut);
  }

  void _previous() {
    if (!_pages.hasClients) return;
    _pages.previousPage(duration: _moveTime, curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _hovering = true,
      onExit: (_) => _hovering = false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (_, constraints) {
              final photoWidth =
                  constraints.maxWidth / widget.perView - widget.gap;
              return SizedBox(
                height: photoWidth / _BridalPhoto.aspectRatio,
                child: PageView.builder(
                  controller: _pages,
                  padEnds: false,
                  onPageChanged: (_) => _startTimer(),
                  itemBuilder: (_, page) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: widget.gap / 2),
                    child: _BridalPhoto(index: page % _count),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _arrow(Icons.chevron_left, 'Previous photo', _previous),
              const SizedBox(width: 12),
              _arrow(Icons.chevron_right, 'Next photo', _next),
            ],
          ),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
      style: IconButton.styleFrom(backgroundColor: Colors.white12),
    );
  }
}

class _BridalPhoto extends StatelessWidget {
  const _BridalPhoto({required this.index});

  static const aspectRatio = 0.72;

  final int index;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<CategoryController>();
    final auth = Get.find<AuthController>();
    final asset = 'assets/images/hero/bridal_${index + 1}.jpg';

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Obx(
              () => StoreImage(
                url: store.bridalPhotoUrl(index),
                fallback: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFF4A1A22),
                    child: Icon(
                      Icons.diamond_outlined,
                      size: 56,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Obx(
                () => auth.isAdmin
                    ? _PhotoButton(onPressed: () => store.pickBridalPhoto(index, asset))
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerText extends StatelessWidget {
  const _BannerText({required this.isWide, required this.onPressed});

  final bool isWide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final align = isWide ? TextAlign.left : TextAlign.center;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          'WEDDINGS AND PARTIES',
          textAlign: align,
          style: const TextStyle(
            color: Color(0xFFE3BE6A),
            fontSize: 13,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Dressed Up Without the Gold Price',
          textAlign: align,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontSize: isWide ? 40 : 28,
                height: 1.2,
              ),
        ),
        const SizedBox(height: 14),
        Text(
          '1 gram gold plated and stone jewellery for weddings, sangeet '
          'and every party in between.',
          textAlign: align,
          style: const TextStyle(
            color: Color(0xE6FFFFFF),
            fontSize: 15,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            foregroundColor: AppColors.primary,
            shape: const StadiumBorder(),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('EXPLORE PARTY WEAR'),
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