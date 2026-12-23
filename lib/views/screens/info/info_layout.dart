import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/shop_info.dart';

/// Title and text used by the About, Contact, Returns and other pages.
class InfoLayout extends StatelessWidget {
  const InfoLayout({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final missing = ShopInfo.missing;

    return PageLayout(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  // Never shown in the released app.
                  if (kDebugMode && missing.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: AppColors.goldLight,
                      child: Text(
                        'Only you see this while testing. Still empty in '
                        'shop_info.dart: ${missing.join(', ')}',
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A heading with a paragraph. Hidden if [text] is empty.
class InfoText extends StatelessWidget {
  const InfoText({super.key, this.heading, required this.text});

  final String? heading;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    final title = heading;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
          ],
          Text(text, style: AppTextStyles.body),
        ],
      ),
    );
  }
}