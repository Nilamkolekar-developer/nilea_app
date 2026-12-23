import 'package:flutter/material.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/price_ranges.dart';

/// A card for each budget.
class PriceSection extends StatelessWidget {
  const PriceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= AppConstants.tabletBreakpoint;
    // One line on a computer, three in each line on smaller screens.
    final perRow = AppConstants.isDesktop(width) ? priceRanges.length : 3;
    final space = isWide ? 20.0 : 10.0;

    return Container(
      width: double.infinity,
      color: AppColors.goldLight,
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.isDesktop(width) ? 64 : 16,
        vertical: 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Text(
                'Shop by Price',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (_, constraints) {
                  final gaps = space * (perRow - 1);
                  // Rounded down, so the last card stays in its line.
                  final cardWidth =
                      ((constraints.maxWidth - gaps) / perRow).floorToDouble();
                  return Wrap(
                    spacing: space,
                    runSpacing: space,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final name in priceRanges.keys)
                        SizedBox(
                          width: cardWidth,
                          child: _PriceCard(name: name, isWide: isWide),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.name, required this.isWide});

  final String name;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    // "Under ₹300" is shown on two lines.
    final split = name.indexOf('₹');
    final style = Theme.of(context).textTheme.headlineMedium;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openShop(ShopFilter(price: name)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: isWide ? 32 : 20,
          ),
          child: Column(
            children: [
              Text(
                split > 0 ? name.substring(0, split).trim() : 'Under',
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(
                  split >= 0 ? name.substring(split) : name,
                  style: style?.copyWith(fontSize: isWide ? 30 : 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}