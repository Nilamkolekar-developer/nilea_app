import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/delivery_line.dart';
import 'package:jewellery_app/common_widgets/option_card.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/logic/controller/order/order_controller.dart';
import 'package:jewellery_app/models/delivery_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/location_service.dart';
import 'package:jewellery_app/services/saved_details_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/price_format.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _pincode = TextEditingController();
  final _note = TextEditingController();

  /// The same for every try, so one order is never saved twice.
  final _orderKey = '${DateTime.now().microsecondsSinceEpoch}-'
      '${Random().nextInt(1 << 31)}';

  /// "latitude,longitude" when the current location is used.
  String _location = '';
  bool _locating = false;

  /// PIN code that belongs to [_location], if known. When the customer types
  /// a different one, the old map location is not sent.
  String _locationPincode = '';

  /// Details from the last order. Null shows the empty form.
  DeliveryDetails? _saved;

  /// Null until the customer chooses.
  bool? _payOnline;
  bool _sending = false;
  int? _orderId;

  @override
  void initState() {
    super.initState();
    final saved = SavedDetailsService.load();
    if (saved == null) {
      _name.text = Get.find<AuthController>().currentUser.value?.name ?? '';
      return;
    }
    _saved = saved;
    _name.text = saved.name;
    _phone.text = saved.phone;
    _street.text = saved.street;
    _city.text = saved.city;
    _pincode.text = saved.pincode;
    _location = saved.location;
    _locationPincode = saved.pincode;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _street.dispose();
    _city.dispose();
    _pincode.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final position = await LocationService.current();
      if (!mounted) return;
      setState(() {
        _location = '${position.latitude.toStringAsFixed(6)},'
            '${position.longitude.toStringAsFixed(6)}';
        _locationPincode = '';
      });

      final address = await ApiService.findAddress(
        position.latitude,
        position.longitude,
      );
      if (!mounted) return;
      _fill(_street, address['street']);
      _fill(_city, address['city']);
      _fill(_pincode, address['pincode']);
      _locationPincode = address['pincode'] as String? ?? '';
      AppMessage.success(
        'Location found',
        'Check the address and add your house or flat number.',
      );
    } on LocationException catch (e) {
      AppMessage.error('Location not available', e.message);
    } on ApiException {
      // The location is known, only its address is not.
      AppMessage.info('Location saved', 'Please type your address below.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Opens the form with the saved details filled in.
  void _changeSaved() => setState(() => _saved = null);

  /// Deletes the saved details from this device and opens an empty form.
  void _removeSaved() {
    SavedDetailsService.remove();
    for (final field in [_name, _phone, _street, _city, _pincode]) {
      field.clear();
    }
    setState(() {
      _saved = null;
      _location = '';
    });
  }

  void _fill(TextEditingController field, Object? value) {
    if (value is String && value.isNotEmpty) field.text = value;
  }

  Future<void> _placeOrder() async {
    if (_sending || !_formKey.currentState!.validate()) return;

    final payOnline = _selectedPayment;
    if (payOnline == null) {
      AppMessage.info('Choose a payment', 'Cash on delivery or online.');
      return;
    }

    final pincode = _pincode.text.trim();
    final sameArea = _locationPincode.isEmpty || _locationPincode == pincode;
    final details = DeliveryDetails(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      street: _street.text.trim(),
      city: _city.text.trim(),
      pincode: pincode,
      location: sameArea ? _location : '',
    );

    setState(() => _sending = true);
    final id = await Get.find<OrderController>().placeOrder(
      key: _orderKey,
      name: details.name,
      phone: details.phone,
      address: details.address,
      location: details.location,
      payOnline: payOnline,
      note: _note.text.trim(),
    );
    if (id != null) await SavedDetailsService.save(details);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _orderId = id;
    });
  }

  bool get _codAllowed =>
      Get.find<BagController>().total <= AppConstants.codLimit;

  /// Cash on delivery does not count if the total is above its limit.
  bool? get _selectedPayment =>
      _payOnline == false && !_codAllowed ? null : _payOnline;

  @override
  Widget build(BuildContext context) {
    final orderId = _orderId;

    return PageLayout(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: orderId != null
                  ? _OrderPlaced(
                      id: orderId,
                      phone: _phone.text.trim(),
                      payOnline: _payOnline ?? false,
                    )
                  : _form(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _form() {
    final bag = Get.find<BagController>();
    final saved = _saved;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Place Your Order',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'We will call you to confirm your order before sending it.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),
          Obx(
            () => _OrderSummary(
              lines: bag.lines,
              itemsTotal: bag.itemsTotal,
              delivery: bag.deliveryRule.value,
              total: bag.total,
            ),
          ),
          const SizedBox(height: 24),
          if (saved != null)
            _SavedDetails(
              details: saved,
              onChange: _changeSaved,
              onRemove: _removeSaved,
            )
          else
            ..._detailFields(),
          const SizedBox(height: 16),
          TextFormField(
            controller: _note,
            maxLength: 500,
            maxLines: 2,
            decoration: _decoration('Note for the shop (optional)'),
          ),
          _heading('Payment'),
          Obx(() {
            final codAllowed = bag.total <= AppConstants.codLimit;
            return Column(
              children: [
                OptionCard(
                  icon: Icons.payments_outlined,
                  title: 'Cash on delivery',
                  subtitle: codAllowed
                      ? 'Pay when you receive your order'
                      : 'Only for orders up to '
                          '${formatPrice(AppConstants.codLimit)}',
                  selected: codAllowed && _payOnline == false,
                  onTap: codAllowed
                      ? () => setState(() => _payOnline = false)
                      : null,
                ),
                const SizedBox(height: 12),
                OptionCard(
                  icon: Icons.credit_card,
                  title: 'Online payment',
                  subtitle: 'UPI, card or net banking. We send you a payment '
                      'link after confirming your order',
                  selected: _payOnline == true,
                  onTap: () => setState(() => _payOnline = true),
                ),
              ],
            );
          }),
          const SizedBox(height: 24),
          Obx(() {
            final cannotOrder = bag.count == 0 || bag.needsSize;
            return ElevatedButton(
              onPressed: _sending || cannotOrder ? null : _placeOrder,
              child: Text(_sending ? 'PLACING ORDER...' : 'PLACE ORDER'),
            );
          }),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => navigateTo(Routes.bagScreen),
            child: const Text('Back to bag'),
          ),
        ],
      ),
    );
  }

  /// Name, phone and address, for a first order or a change.
  List<Widget> _detailFields() => [
        TextFormField(
          controller: _name,
          validator: _required,
          maxLength: 100,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          decoration: _decoration('Full name'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _phone,
          validator: _validPhone,
          maxLength: 10,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _decoration('Mobile number').copyWith(
            prefixText: '+91 ',
          ),
        ),
        const SizedBox(height: 8),
        _heading('Delivery address'),
        OptionCard(
          icon: Icons.my_location,
          title: 'Use my current location',
          subtitle: _locating
              ? 'Finding your address...'
              : 'Fills in the address for you',
          selected: _location.isNotEmpty,
          isLoading: _locating,
          onTap: _locating ? null : _useCurrentLocation,
        ),
        const SizedBox(height: 12),
        OptionCard(
          icon: Icons.edit_location_alt_outlined,
          title: 'Enter address manually',
          subtitle: 'Type your address below',
          selected: _location.isEmpty && !_locating,
          onTap: _locating ? null : () => setState(() => _location = ''),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _street,
          validator: _validAddress,
          maxLength: 350,
          maxLines: 2,
          decoration: _decoration('House or flat number, building, street'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _city,
          validator: _required,
          maxLength: 80,
          textInputAction: TextInputAction.next,
          decoration: _decoration('City'),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _pincode,
          validator: _validPincode,
          maxLength: 6,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _decoration('PIN code'),
        ),
        if (_location.isNotEmpty)
          const Text(
            'Address data © OpenStreetMap contributors',
            style: AppTextStyles.caption,
          ),
      ];

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 12),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      );

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        border: const OutlineInputBorder(),
      );

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  String? _validPhone(String? value) =>
      RegExp(r'^[6-9][0-9]{9}$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid 10-digit mobile number';

  String? _validPincode(String? value) =>
      RegExp(r'^[1-9][0-9]{5}$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid 6-digit PIN code';

  String? _validAddress(String? value) => (value?.trim().length ?? 0) < 5
      ? 'Enter your full address'
      : null;
}

class _SavedDetails extends StatelessWidget {
  const _SavedDetails({
    required this.details,
    required this.onChange,
    required this.onRemove,
  });

  final DeliveryDetails details;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Deliver to', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Text(
            details.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text('+91 ${details.phone}', style: AppTextStyles.body),
          Text(details.address, style: AppTextStyles.body),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: onChange,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Change'),
              ),
              TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Remove from this device'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({
    required this.lines,
    required this.itemsTotal,
    required this.delivery,
    required this.total,
  });

  final List<BagLine> lines;
  final int itemsTotal;
  final DeliveryModel delivery;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: lines.isEmpty
          ? const Text('Your bag is empty.', style: AppTextStyles.body)
          : Column(
              children: [
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(line.title),
                        ),
                        const SizedBox(width: 12),
                        Text(formatPrice(line.total)),
                      ],
                    ),
                  ),
                const Divider(color: AppColors.divider),
                const SizedBox(height: 6),
                DeliveryLine(rule: delivery, itemsTotal: itemsTotal),
                Row(
                  children: [
                    const Expanded(child: Text('Total')),
                    Text(
                      formatPrice(total),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _OrderPlaced extends StatelessWidget {
  const _OrderPlaced({
    required this.id,
    required this.phone,
    required this.payOnline,
  });

  final int id;
  final String phone;
  final bool payOnline;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.check_circle, size: 72, color: Color(0xFF2E7D32)),
          const SizedBox(height: 20),
          Text(
            'Thank You for Your Order',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'Order number: $id',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'We will call you on +91 $phone to confirm it. '
            '${payOnline ? 'Then we will send you the payment link.' : 'Please pay in cash on delivery.'}',
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () => navigateTo(Routes.homeScreen),
            child: const Text('BACK TO HOME'),
          ),
        ],
      ),
    );
  }
}