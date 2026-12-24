import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/nila_logo.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/shop_info.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  static const _about = {
    'About Us': Routes.aboutScreen,
    'Care and Packaging': Routes.careScreen,
    'Contact Us': Routes.contactScreen,
  };

  static const _service = {
    'My Orders': Routes.myOrdersScreen,
    'Track My Order': Routes.trackScreen,
    'Delivery and Returns': Routes.returnsScreen,
    'Privacy Policy': Routes.privacyScreen,
    'Common Questions': Routes.contactScreen,
  };

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return Container(
      width: double.infinity,
      color: AppColors.primary,
      // More space on the right, where the round buttons of the page are.
      padding: isWide
          ? const EdgeInsets.fromLTRB(64, 44, 100, 28)
          : const EdgeInsets.fromLTRB(24, 40, 24, 28),
      child: isWide ? _wide() : _phone(),
    );
  }

  Widget _wide() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(flex: 6, child: _Intro()),
            const SizedBox(width: 48),
            Expanded(flex: 3, child: _shop()),
            Expanded(flex: 4, child: _pages('About Nila', _about)),
            Expanded(flex: 4, child: _pages('Customer Service', _service)),
            if (_Contact.hasAny) const Expanded(flex: 4, child: _Contact()),
          ],
        ),
        const SizedBox(height: 28),
        const Row(
          children: [
            Expanded(child: _Copyright()),
            _SocialButtons(),
          ],
        ),
      ],
    );
  }

  Widget _phone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Intro(),
        const SizedBox(height: 32),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _shop()),
            const SizedBox(width: 16),
            Expanded(child: _pages('About Nila', _about)),
          ],
        ),
        const SizedBox(height: 28),
        _pages('Customer Service', _service),
        if (_Contact.hasAny) ...[
          const SizedBox(height: 28),
          const _Contact(),
        ],
        const SizedBox(height: 28),
        const _SocialButtons(),
        const SizedBox(height: 20),
        const _Copyright(),
      ],
    );
  }

  Widget _shop() {
    return _Links('Shop', [
      for (final category in DummyDataService.categories)
        _Link(
          category.name,
          () => openShop(ShopFilter(category: category.name)),
        ),
    ]);
  }

  Widget _pages(String title, Map<String, String> pages) {
    return _Links(title, [
      for (final page in pages.entries)
        _Link(page.key, () => navigateTo(page.value)),
    ]);
  }
}

/// Logo and a few words about the jewellery.
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NilaLogo(height: 84, onDark: true),
        SizedBox(height: 16),
        Text(
          'Light, pretty pieces for the office, for parties and for every '
          'day, in 1 gram gold plated, oxidised and silver. You will find the '
          'material on the page of each piece.',
          style: TextStyle(color: Colors.white, height: 1.7),
        ),
      ],
    );
  }
}

/// Phone, email, timings and address. Only those that are filled in.
class _Contact extends StatelessWidget {
  const _Contact();

  static bool get hasAny =>
      ShopInfo.phone.isNotEmpty ||
      ShopInfo.email.isNotEmpty ||
      ShopInfo.timings.isNotEmpty ||
      ShopInfo.address.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return const _Links('Contact us', [
      if (ShopInfo.phone != '') _Link('+91 ${ShopInfo.phone}', LinkService.call),
      if (ShopInfo.email != '') _Link(ShopInfo.email, LinkService.email),
      if (ShopInfo.address != '') _Link(ShopInfo.address, LinkService.map),
      if (ShopInfo.timings != '')
        Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text(
            ShopInfo.timings,
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
        ),
    ]);
  }
}

/// A title with links below it.
class _Links extends StatelessWidget {
  const _Links(this.title, this.links);

  final String title;
  final List<Widget> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: Colors.white, fontSize: 20),
        ),
        const SizedBox(height: 12),
        ...links,
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onPressed);

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 6),
        minimumSize: Size.zero,
        alignment: Alignment.centerLeft,
        // Without this, Flutter adds a large gap around each link.
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label),
    );
  }
}

class _Copyright extends StatelessWidget {
  const _Copyright();

  @override
  Widget build(BuildContext context) {
    return Text(
      '© ${DateTime.now().year} Nila Jewellery. All rights reserved.',
      style: const TextStyle(color: Colors.white70, fontSize: 13),
    );
  }
}

/// Round buttons. Only for the accounts that are filled in.
class _SocialButtons extends StatelessWidget {
  const _SocialButtons();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ShopInfo.instagram.isNotEmpty)
          _button(
            Icons.photo_camera_outlined,
            'Instagram',
            LinkService.instagram,
          ),
        if (ShopInfo.whatsapp.isNotEmpty)
          _button(Icons.chat_outlined, 'WhatsApp', LinkService.whatsapp),
        if (ShopInfo.email.isNotEmpty)
          _button(Icons.mail_outline, 'Email', LinkService.email),
      ],
    );
  }

  Widget _button(IconData icon, String name, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: IconButton(
        tooltip: name,
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white),
        ),
      ),
    );
  }
}