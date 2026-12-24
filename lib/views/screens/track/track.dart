import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/customer_order_card.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/models/tracked_order_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/saved_details_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';

/// Shows where an order is. Opened with the order number as argument, it
/// searches right away.
class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _phone = TextEditingController();

  TrackedOrder? _order;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _phone.text = SavedDetailsService.load()?.phone ?? '';
    final id = Get.arguments;
    if (id is! int) return;
    _id.text = '$id';
    if (_phone.text.isEmpty) return;
    // The form is ready only after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _track());
  }

  @override
  void dispose() {
    _id.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _track() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _order = null;
    });
    try {
      final result = await ApiService.trackOrder(
        int.parse(_id.text),
        _phone.text,
      );
      if (mounted) setState(() => _order = TrackedOrder.fromJson(result));
    } on ApiException catch (e) {
      if (mounted) AppMessage.error('Order not found', e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >=
        AppConstants.tabletBreakpoint;
    final order = _order;

    return PageLayout(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Track My Order',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Type your order number and the mobile number you ordered '
                    'with.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 24),
                  _form(isWide),
                  if (order != null) ...[
                    const SizedBox(height: 24),
                    CustomerOrderCard(order: order),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _form(bool isWide) {
    final id = _numberField(
      controller: _id,
      label: 'Order number',
      maxLength: 9,
      isValid: (text) => (int.tryParse(text) ?? 0) > 0,
      error: 'Type your order number',
    );
    final phone = _numberField(
      controller: _phone,
      label: 'Mobile number',
      maxLength: 10,
      isValid: RegExp(r'^[6-9]\d{9}$').hasMatch,
      error: 'Type the 10-digit mobile number',
    );
    final button = SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _track,
        child: Text(_isLoading ? 'PLEASE WAIT...' : 'TRACK'),
      ),
    );

    return Form(
      key: _formKey,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: id),
                const SizedBox(width: 14),
                Expanded(child: phone),
                const SizedBox(width: 14),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                id,
                const SizedBox(height: 14),
                phone,
                const SizedBox(height: 14),
                button,
              ],
            ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required int maxLength,
    required bool Function(String text) isValid,
    required String error,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.search,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(maxLength),
      ],
      validator: (text) => isValid(text ?? '') ? null : error,
      onFieldSubmitted: (_) => _track(),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}