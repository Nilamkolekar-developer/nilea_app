import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/shop/shop_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';

/// Filters with the number of pieces: at the side on a computer, in a sheet on
/// a phone.
class ShopFilters extends StatelessWidget {
  const ShopFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = Get.find<ShopController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Filters',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontSize: 24),
                ),
              ),
              Obx(
                () => shop.filterCount > 0
                    ? TextButton(
                        onPressed: shop.clearFilters,
                        child: const Text('Clear all'),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        const Divider(color: AppColors.divider),
        _Group(
          title: 'Type',
          names: shop.types,
          count: shop.typeCount,
          isSelected: shop.selectedTypes.contains,
          onTap: shop.toggleType,
        ),
        _Group(
          title: 'Style',
          names: shop.styles,
          count: shop.styleCount,
          isSelected: shop.selectedStyles.contains,
          onTap: shop.toggleStyle,
        ),
        _Group(
          title: 'Price',
          names: shop.prices,
          count: shop.priceCount,
          isSelected: (price) => shop.selectedPrice.value == price,
          onTap: shop.togglePrice,
          isSingle: true,
        ),
      ],
    );
  }
}

/// A title that opens and closes, with the choices below it.
class _Group extends StatefulWidget {
  const _Group({
    required this.title,
    required this.names,
    required this.count,
    required this.isSelected,
    required this.onTap,
    this.isSingle = false,
  });

  final String title;
  final List<String> names;
  final int Function(String name) count;
  final bool Function(String name) isSelected;
  final ValueChanged<String> onTap;

  /// Only one can be chosen, so the boxes are round.
  final bool isSingle;

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  bool _isOpen = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _isOpen = !_isOpen),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  _isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
        if (_isOpen)
          Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final name in widget.names) _choice(name)],
            ),
          ),
        const SizedBox(height: 8),
        const Divider(color: AppColors.divider),
      ],
    );
  }

  Widget _choice(String name) {
    final count = widget.count(name);
    final isSelected = widget.isSelected(name);
    // A choice without pieces cannot be added, but it can be removed.
    final isEnabled = count > 0 || isSelected;
    final color = isEnabled ? AppColors.primary : Colors.black38;

    final IconData icon;
    if (widget.isSingle) {
      icon = isSelected
          ? Icons.radio_button_checked
          : Icons.radio_button_unchecked;
    } else {
      icon = isSelected ? Icons.check_box : Icons.check_box_outline_blank;
    }

    return Semantics(
      checked: isSelected,
      enabled: isEnabled,
      child: InkWell(
        onTap: isEnabled ? () => widget.onTap(name) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text('$name ($count)', style: TextStyle(color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The filters on a phone.
void showFilterSheet(BuildContext context) {
  final shop = Get.find<ShopController>();

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (sheetContext) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.85,
        child: Column(
          children: [
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: ShopFilters(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Obx(
                    () => Text('Show ${shop.visibleProducts.length} pieces'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}