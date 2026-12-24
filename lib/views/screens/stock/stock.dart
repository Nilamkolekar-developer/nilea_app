import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/common_widgets/product_photo.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/product/product_controller.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';

enum _Filter {
  all('All'),
  soldOut('Sold out'),
  low('Few left'),
  notCounted('Not counted');

  const _Filter(this.label);

  final String label;

  bool matches(ProductModel product) => switch (this) {
        _Filter.all => true,
        _Filter.soldOut => product.isSoldOut,
        _Filter.low => product.isLow,
        _Filter.notCounted => product.stock == null,
      };
}

/// The stock of all products in one table, for the admin and managers.
class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final _auth = Get.find<AuthController>();
  final _products = Get.find<ProductController>();
  final _search = TextEditingController();
  late final Worker _productWatcher;

  /// Product id -> its text box.
  final _fields = <int, TextEditingController>{};

  /// Product id -> the stock before the admin typed. Only changed products.
  final _before = <int, int?>{};
  _Filter _filter = _Filter.all;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fillFields();
    _productWatcher = ever(_products.products, (_) => setState(_fillFields));
  }

  @override
  void dispose() {
    _productWatcher.dispose();
    _search.dispose();
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  /// Shows the latest stock, but never over something that is being typed.
  void _fillFields() {
    for (final product in _products.products) {
      final field = _fields[product.id] ??= TextEditingController();
      final text = product.stock?.toString() ?? '';
      if (!_before.containsKey(product.id) && field.text != text) {
        field.text = text;
      }
    }
  }

  void _typed(ProductModel product) {
    setState(() {
      final before = _before.putIfAbsent(product.id, () => product.stock);
      // Typed back to the old number, so there is nothing to save.
      if (int.tryParse(_fields[product.id]!.text) == before) {
        _before.remove(product.id);
      }
    });
  }

  Future<void> _save() async {
    if (_saving || _before.isEmpty) return;
    final sent = Map<int, int?>.of(_before);
    setState(() => _saving = true);
    final saved = await Get.find<StoreController>().saveChange(
      () => ApiService.setStock([
        for (final change in sent.entries)
          {
            'id': change.key,
            // An empty box is not counted.
            'stock': int.tryParse(_fields[change.key]!.text),
            'stockBefore': change.value,
          },
      ]),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (saved) {
        _before.clear();
        _fillFields();
      }
    });
    if (saved) AppMessage.success('Stock saved', '${sent.length} changed.');
  }

  /// Matches the search, sorted by category and name.
  List<ProductModel> get _searched {
    final text = _search.text.trim().toLowerCase();
    return _products.products
        .where(
          (p) => '${p.name} ${p.category}'.toLowerCase().contains(text),
        )
        .toList()
      ..sort((a, b) {
        final byCategory = a.category.compareTo(b.category);
        return byCategory != 0 ? byCategory : a.name.compareTo(b.name);
      });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppConstants.isDesktop(MediaQuery.of(context).size.width);

    return PageLayout(
      showAnnouncement: false,
      showFooter: false,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 64 : 16,
            vertical: 32,
          ),
          child: Obx(
            () => _auth.isAdmin
                ? _page(context, isWide)
                : const Text(
                    'Sign in as admin to see the stock.',
                    style: AppTextStyles.body,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _page(BuildContext context, bool isWide) {
    final searched = _searched;
    final shown = searched.where(_filter.matches).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Stock',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            _saveButton(),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Write how many pieces you have. 0 is sold out. Empty is not '
          'counted, so it never sells out.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 340,
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search name or category',
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.surface,
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            for (final filter in _Filter.values)
              ChoiceChip(
                label: Text(
                  '${filter.label} '
                  '(${searched.where(filter.matches).length})',
                ),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (shown.isEmpty)
          const Text('No products here.', style: AppTextStyles.body)
        else if (isWide)
          _table(shown)
        else
          ...shown.map(_card),
        if (shown.length > 8) ...[
          const SizedBox(height: 20),
          Align(alignment: Alignment.centerRight, child: _saveButton()),
        ],
      ],
    );
  }

  Widget _saveButton() {
    final count = _before.length;
    return ElevatedButton(
      onPressed: _saving || count == 0 ? null : _save,
      child: Text(
        _saving ? 'SAVING...' : (count == 0 ? 'SAVE' : 'SAVE ($count)'),
      ),
    );
  }

  Widget _table(List<ProductModel> products) {
    const heading = TextStyle(fontWeight: FontWeight.w600);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {
          0: FixedColumnWidth(96),
          1: FlexColumnWidth(3),
          2: FlexColumnWidth(2),
          3: FixedColumnWidth(160),
          4: FixedColumnWidth(150),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.divider),
        ),
        children: [
          TableRow(
            decoration: const BoxDecoration(color: AppColors.goldLight),
            children: [
              for (final title in [
                'Photo',
                'Name',
                'Category',
                'Now',
                'Pieces',
              ])
                _cell(Text(title, style: heading)),
            ],
          ),
          for (final product in products)
            TableRow(
              key: ValueKey(product.id),
              children: [
                _cell(_photo(product)),
                _cell(Text(product.name, style: heading)),
                _cell(Text(product.category)),
                _cell(_state(product)),
                _cell(_box(product)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Align(alignment: Alignment.centerLeft, child: child),
      );

  /// A phone is too narrow for the table.
  Widget _card(ProductModel product) {
    return Container(
      key: ValueKey(product.id),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          _photo(product),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(product.category, style: AppTextStyles.caption),
                _state(product),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _box(product),
        ],
      ),
    );
  }

  Widget _photo(ProductModel product) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 52,
          height: 52,
          child: ProductPhoto(product: product, iconSize: 24),
        ),
      );

  /// What is saved now.
  Widget _state(ProductModel product) {
    final needsPieces = product.isSoldOut || product.isLow;
    return Text(
      product.isSoldOut
          ? 'Sold out'
          : product.stock == null
              ? 'Not counted'
              : '${product.stock} left',
      style: TextStyle(
        color: needsPieces ? const Color(0xFFC62828) : AppColors.textMuted,
        fontWeight: needsPieces ? FontWeight.w600 : null,
      ),
    );
  }

  Widget _box(ProductModel product) {
    return SizedBox(
      width: 90,
      child: TextField(
        controller: _fields[product.id],
        enabled: !_saving,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        // Enter goes to the next product.
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(5),
        ],
        onChanged: (_) => _typed(product),
        decoration: InputDecoration(
          hintText: '-',
          isDense: true,
          // Gold until it is saved.
          filled: _before.containsKey(product.id),
          fillColor: AppColors.goldLight,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}