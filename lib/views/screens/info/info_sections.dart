import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/photo_button.dart';
import 'package:jewellery_app/common_widgets/store_image.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/category/category_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

/// Dark colour of the information pages.
const infoMaroon = Color(0xFF2B0A10);

/// Gold that is dark enough for text and icons on white.
const infoGold = Color(0xFF8A6116);

/// Height of the photo in the top banner on a computer.
const _topArchHeight = 280.0;

/// Height of the photos next to text on a computer.
const _archHeight = 400.0;

/// Height of both on a phone.
const _archHeightPhone = 260.0;

/// All sections of these pages start and end at the same place.
const _contentWidth = 1200.0;

/// A photo of an information page. Add new ones at the end, because the
/// server saves each photo by its position in this list.
enum InfoPhoto {
  careTop('assets/images/hero/care_top.jpg', PhotoShape.careTop),
  careTips('assets/images/categories/bracelet.jpg', PhotoShape.careRow),
  careGift('assets/images/hero/packaging.jpg', PhotoShape.careRow),
  returnsTop('assets/images/hero/returns_top.jpg', PhotoShape.careTop),
  returnsRules('assets/images/hero/packaging.jpg', PhotoShape.careRow),
  contactTop('assets/images/hero/contact_top.jpg', PhotoShape.careTop),
  contactShop('assets/images/hero/bridal_3.jpg', PhotoShape.careRow),
  aboutTop('assets/images/hero/about_top.jpg', PhotoShape.careTop),
  aboutStory(
    'assets/images/products/rose_gold_pendant.jpg',
    PhotoShape.careRow,
  ),
  aboutOffice('assets/images/categories/bracelet.jpg', PhotoShape.styleCard),
  aboutParty('assets/images/hero/bridal_3.jpg', PhotoShape.styleCard),
  aboutGenZ('assets/images/categories/charm_bracelet.jpg', PhotoShape.styleCard),
  materialGold('assets/images/products/mangalsutra.jpg', PhotoShape.styleCard),
  materialOxidised('assets/images/categories/payal.jpg', PhotoShape.styleCard),
  materialSilver(
    'assets/images/categories/charm_bracelet.jpg',
    PhotoShape.styleCard,
  ),
  behindChoose('assets/images/products/emerald_ring.jpg', PhotoShape.styleCard),
  behindPack('assets/images/hero/packaging.jpg', PhotoShape.styleCard),
  behindNote(
    'assets/images/products/pearl_drop_earrings.jpg',
    PhotoShape.styleCard,
  ),
  privacyTop('assets/images/hero/packaging.jpg', PhotoShape.careTop);

  const InfoPhoto(this.asset, this.shape);

  /// Shown until the admin adds a photo.
  final String asset;
  final PhotoShape shape;
}

/// Fills its space with the photo. The admin also gets a button to change it.
class InfoPhotoBox extends StatelessWidget {
  const InfoPhotoBox(
    this.photo, {
    super.key,
    this.sampleAlignment = Alignment.center,
    this.buttonAlignment = Alignment.topRight,
    this.overlay,
  });

  final InfoPhoto photo;

  /// The part to keep of the sample photo, shown until the admin adds one.
  final Alignment sampleAlignment;

  /// Where the admin's button is.
  final Alignment buttonAlignment;

  /// Shown over the photo and under the button.
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<CategoryController>();
    final auth = Get.find<AuthController>();
    final onTop = overlay;

    return Stack(
      fit: StackFit.expand,
      children: [
        Obx(
          () => StoreImage(
            url: store.carePhotoUrl(photo.index),
            fallback: Image.asset(
              photo.asset,
              fit: BoxFit.cover,
              alignment: sampleAlignment,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: AppColors.goldLight),
            ),
          ),
        ),
        if (onTop != null) Positioned.fill(child: onTop),
        Positioned.fill(
          child: Container(
            alignment: buttonAlignment,
            padding: const EdgeInsets.all(12),
            child: Obx(
              () => auth.isAdmin
                  ? PhotoButton(
                      onPressed: () => store.pickCarePhoto(
                        photo.index,
                        photo.shape,
                        photo.asset,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

/// The page title next to a photo in an arch. On a phone the photo is above
/// the title.
class InfoTopPhoto extends StatelessWidget {
  const InfoTopPhoto({
    super.key,
    required this.photo,
    required this.title,
    required this.text,
    required this.isWide,
  });

  /// The jewellery is on the right side of the sample photos.
  static const _onRight = Alignment(0.72, 0);

  static const _middle = Color(0xFF5A3A3C);
  static const _beige = Color(0xFFB3A399);

  final InfoPhoto photo;
  final String title;
  final String text;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.5, 0.7],
            colors: [_beige, _middle, infoMaroon],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: _ArchPhoto(
                photo,
                height: _archHeightPhone,
                sampleAlignment: _onRight,
              )),
            const SizedBox(height: 24),
            _words(),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          stops: [0, 0.45, 1],
          colors: [infoMaroon, _middle, _beige],
        ),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentWidth),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: _words(),
                  ),
                ),
              ),
              const SizedBox(width: 40),
              _ArchPhoto(
                photo,
                height: _topArchHeight,
                sampleAlignment: _onRight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _words() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoTitle(title, color: Colors.white, size: isWide ? 44 : 34),
        const SizedBox(height: 10),
        Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontSize: isWide ? 18 : 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

/// A photo with a round top and a thin gold line around it.
class _ArchPhoto extends StatelessWidget {
  const _ArchPhoto(
    this.photo, {
    required this.height,
    this.sampleAlignment = Alignment.center,
    this.lineColor = const Color(0xFFE3C36A),
  });

  static const _space = 12.0;

  final InfoPhoto photo;
  final double height;
  final Alignment sampleAlignment;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    final width = height * photo.shape.ratio;

    return Container(
      padding: const EdgeInsets.all(_space),
      decoration: BoxDecoration(
        border: Border.all(color: lineColor, width: 2),
        borderRadius: _arch(width / 2 + _space, 24),
      ),
      child: ClipRRect(
        borderRadius: _arch(width / 2, 14),
        child: SizedBox(
          width: width,
          height: height,
          child: InfoPhotoBox(
            photo,
            sampleAlignment: sampleAlignment,
            // The round top would hide a button in the corner.
            buttonAlignment: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }

  BorderRadius _arch(double top, double bottom) => BorderRadius.vertical(
        top: Radius.circular(top),
        bottom: Radius.circular(bottom),
      );
}

/// A photo in an arch with the text next to it. On a phone the photo is above
/// the text.
class InfoPhotoRow extends StatelessWidget {
  const InfoPhotoRow({
    super.key,
    required this.photo,
    required this.isWide,
    required this.child,
    this.photoFirst = false,
    this.color = AppColors.surface,
  });

  final InfoPhoto photo;
  final bool isWide;
  final bool photoFirst;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final arch = _ArchPhoto(
      photo,
      height: isWide ? _archHeight : _archHeightPhone,
      lineColor: AppColors.gold,
    );

    if (!isWide) {
      return Container(
        color: color,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: arch),
            const SizedBox(height: 28),
            child,
          ],
        ),
      );
    }

    final text = Expanded(
      child: Align(
        alignment: Alignment.centerLeft,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: child,
        ),
      ),
    );

    return Container(
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 32),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentWidth),
          child: Row(
            children: [
              photoFirst ? arch : text,
              const SizedBox(width: 80),
              photoFirst ? text : arch,
            ],
          ),
        ),
      ),
    );
  }
}

/// Tells the developer what is still empty. Use it only in debug mode.
class InfoMissingNote extends StatelessWidget {
  const InfoMissingNote({super.key, required this.missing, this.file});

  final List<String> missing;
  final String? file;

  @override
  Widget build(BuildContext context) {
    if (missing.isEmpty) return const SizedBox.shrink();
    final where = file == null ? '' : ' in $file';

    return Container(
      width: double.infinity,
      color: AppColors.goldLight,
      padding: const EdgeInsets.all(16),
      child: Text(
        'Only you see this while testing. Still empty$where, so hidden from '
        'customers: ${missing.join(', ')}',
      ),
    );
  }
}

class InfoTitle extends StatelessWidget {
  const InfoTitle(
    this.text, {
    super.key,
    this.color = AppColors.primary,
    this.size = 32,
    this.align,
  });

  final String text;
  final Color color;
  final double size;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      style: Theme.of(context)
          .textTheme
          .headlineMedium
          ?.copyWith(color: color, fontSize: size, height: 1.2),
    );
  }
}