import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/announcement_bar.dart';
import 'package:jewellery_app/common_widgets/app_footer.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/shop_info.dart';

/// The header stays at the top and only [children] scroll.
class PageLayout extends StatefulWidget {
  const PageLayout({
    super.key,
    required this.children,
    this.showAnnouncement = true,
    this.showFooter = true,
  });

  final List<Widget> children;
  final bool showAnnouncement;

  /// Also shows the round WhatsApp and "to the top" buttons.
  final bool showFooter;

  @override
  State<PageLayout> createState() => _PageLayoutState();
}

class _PageLayoutState extends State<PageLayout> {
  final _scroll = ScrollController();

  /// True after the customer has scrolled down.
  final _isDown = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _isDown.value = _scroll.offset > 400);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _isDown.dispose();
    super.dispose();
  }

  void _toTop() => _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          if (widget.showAnnouncement) const AnnouncementBar(),
          const AppHeader(),
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: Column(
                      children: [
                        ...widget.children,
                        if (widget.showFooter) const AppFooter(),
                      ],
                    ),
                  ),
                ),
                if (widget.showFooter)
                  Positioned(right: 20, bottom: 20, child: _roundButtons()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ShopInfo.whatsapp.isNotEmpty)
          _roundButton(
            icon: Icons.chat,
            name: 'Message us on WhatsApp',
            color: const Color(0xFF1B8748),
            iconColor: Colors.white,
            onPressed: LinkService.whatsapp,
          ),
        ValueListenableBuilder(
          valueListenable: _isDown,
          builder: (_, isDown, __) => isDown
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _roundButton(
                    icon: Icons.keyboard_arrow_up,
                    name: 'To the top',
                    color: Colors.white,
                    iconColor: AppColors.primary,
                    onPressed: _toTop,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _roundButton({
    required IconData icon,
    required String name,
    required Color color,
    required Color iconColor,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: name,
      onPressed: onPressed,
      icon: Icon(icon, size: 26),
      style: IconButton.styleFrom(
        backgroundColor: color,
        foregroundColor: iconColor,
        fixedSize: const Size(52, 52),
        elevation: 4,
        shadowColor: Colors.black,
      ),
    );
  }
}