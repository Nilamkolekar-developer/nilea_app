import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/coupon_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';

/// Lets the admin add and delete coupons.
class CouponsDialog extends StatefulWidget {
  const CouponsDialog({super.key});

  @override
  State<CouponsDialog> createState() => _CouponsDialogState();
}

class _CouponsDialogState extends State<CouponsDialog> {
  final _store = Get.find<StoreController>();
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _value = TextEditingController();
  final _minTotal = TextEditingController();
  final _maxDiscount = TextEditingController();
  bool _isPercent = true;
  bool _once = false;
  bool _shown = true;
  DateTime? _ends;
  bool _saving = false;

  /// Null while loading.
  List<CouponModel>? _coupons;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    _minTotal.dispose();
    _maxDiscount.dispose();
    super.dispose();
  }

  static int _number(TextEditingController field) =>
      int.tryParse(field.text) ?? 0;

  Future<void> _load() async {
    try {
      final list = await ApiService.getCoupons();
      if (!mounted) return;
      setState(() {
        _error = null;
        _coupons = [
          for (final item in list)
            CouponModel.fromJson(item as Map<String, dynamic>),
        ];
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final coupon = CouponModel(
      code: _code.text.trim().toUpperCase(),
      isPercent: _isPercent,
      value: _number(_value),
      minTotal: _number(_minTotal),
      maxDiscount: _isPercent ? _number(_maxDiscount) : 0,
      ends: _ends,
      once: _once,
      shown: _shown,
    );
    setState(() => _saving = true);
    final saved =
        await _store.saveChange(() => ApiService.saveCoupon(coupon));
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (saved) {
        for (final field in [_code, _value, _minTotal, _maxDiscount]) {
          field.clear();
        }
        _ends = null;
      }
    });
    if (saved) await _load();
  }

  Future<void> _delete(CouponModel coupon) async {
    final deleted = await _store
        .saveChange(() => ApiService.deleteCoupon(coupon.code));
    if (deleted && mounted) await _load();
  }

  Future<void> _chooseEnd() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = await showDatePicker(
      context: context,
      helpText: 'Last day of the coupon',
      initialDate: _ends ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 730)),
    );
    if (day != null && mounted) setState(() => _ends = day);
  }

  String? _validCode(String? value) =>
      RegExp(r'^[A-Za-z0-9]{3,20}$').hasMatch(value?.trim() ?? '')
          ? null
          : '3 to 20 letters and numbers, no spaces';

  String? _validValue(String? value) {
    final number = int.tryParse(value ?? '') ?? 0;
    if (number < 1) return 'Write the discount';
    if (_isPercent && number > 90) return '90% at most';
    return null;
  }

  String? _validMinTotal(String? _) =>
      !_isPercent && _number(_minTotal) <= _number(_value)
          ? 'Must be more than the discount'
          : null;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Coupons'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._list(),
              const Divider(height: 32),
              _form(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'PLEASE WAIT...' : 'ADD COUPON'),
        ),
      ],
    );
  }

  List<Widget> _list() {
    final error = _error;
    final coupons = _coupons;
    if (error != null) {
      return [Text(error, style: const TextStyle(color: Colors.redAccent))];
    }
    if (coupons == null) return const [Text('Loading...')];
    if (coupons.isEmpty) return const [Text('No coupons yet.')];

    return [
      for (final coupon in coupons)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            coupon.hasEnded ? '${coupon.code} (ended)' : coupon.code,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            [
              coupon.title,
              if (coupon.rules.isNotEmpty) coupon.rules,
              if (!coupon.shown) 'Hidden, only for people who know the code',
            ].join('\n'),
          ),
          trailing: IconButton(
            tooltip: 'Delete ${coupon.code}',
            onPressed: () => _delete(coupon),
            icon: const Icon(Icons.delete_outline),
          ),
        ),
    ];
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New coupon', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextFormField(
            controller: _code,
            validator: _validCode,
            textCapitalization: TextCapitalization.characters,
            decoration: _decoration('Code, for example WELCOME10'),
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Percent (%)')),
              ButtonSegment(value: false, label: Text('Rupees (₹)')),
            ],
            selected: {_isPercent},
            onSelectionChanged: (choice) =>
                setState(() => _isPercent = choice.first),
          ),
          const SizedBox(height: 12),
          _numberField(
            _value,
            _isPercent ? 'Discount in %' : 'Discount in ₹',
            _validValue,
          ),
          if (_isPercent)
            _numberField(_maxDiscount, 'Largest discount in ₹ (optional)'),
          _numberField(
            _minTotal,
            _isPercent
                ? 'Smallest order in ₹ (optional)'
                : 'Smallest order in ₹',
            _validMinTotal,
          ),
          OutlinedButton.icon(
            onPressed: _chooseEnd,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(
              _ends == null
                  ? 'Last day (optional)'
                  : 'Last day: ${DateFormat('d MMM yyyy').format(_ends!)}',
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primary,
            title: const Text('Only one time for each phone number'),
            value: _once,
            onChanged: (value) => setState(() => _once = value ?? false),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primary,
            title: const Text('Show to all customers in the bag'),
            value: _shown,
            onChanged: (value) => setState(() => _shown = value ?? true),
          ),
          const Text(
            'The same code again replaces the old coupon.',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _numberField(
    TextEditingController field,
    String label, [
    FormFieldValidator<String>? validator,
  ]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: field,
        validator: validator,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(5),
        ],
        decoration: _decoration(label),
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
      );
}