import 'dart:async';
import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/price_format.dart';

/// The payment step of an online order, on the page of Razorpay. The order is
/// confirmed only after the payment. The server asks Razorpay if the money has come, so this widget only shows the answer.
class OrderPayment extends StatefulWidget {
  const OrderPayment({
    super.key,
    required this.orderId,
    required this.orderKey,
    required this.total,
    required this.onPaid,
    required this.onChooseAgain,
  });

  final int orderId;
  final String orderKey;
  final int total;
  final VoidCallback onPaid;

  /// Called after the unpaid order is dropped.
  final VoidCallback onChooseAgain;

  @override
  State<OrderPayment> createState() => _OrderPaymentState();
}

class _OrderPaymentState extends State<OrderPayment> {
  static const _checkEvery = Duration(seconds: 4);

  /// Address of the payment page. Empty until the server sends it.
  String _url = '';
  String? _error;
  bool _isTest = false;
  bool _isLeaving = false;
  Timer? _timer;

  bool get _isWaiting => _timer != null;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Gets the payment page first, so the button can open it right away.
  /// Browsers block pages that open later than the tap.
  Future<void> _prepare() async {
    setState(() => _error = null);
    try {
      final result =
          await ApiService.startPayment(widget.orderId, widget.orderKey);
      if (!mounted) return;
      if (result['paid'] as bool) return widget.onPaid();
      setState(() {
        _url = result['url'] as String;
        _isTest = result['test'] as bool;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _pay() {
    LinkService.payment(_url);
    _timer?.cancel();
    setState(() => _timer = Timer.periodic(_checkEvery, (_) => _check()));
  }

  Future<void> _check() async {
    try {
      final paid = await ApiService.isPaid(widget.orderId, widget.orderKey);
      if (paid && mounted) widget.onPaid();
    } on ApiException {
      // The next check tries again.
    }
  }

  Future<void> _chooseAgain() async {
    setState(() => _isLeaving = true);
    try {
      final paid =
          await ApiService.cancelPayment(widget.orderId, widget.orderKey);
      if (!mounted) return;
      paid ? widget.onPaid() : widget.onChooseAgain();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppMessage.error('Not changed', e.message);
      setState(() => _isLeaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Pay to Confirm Your Order',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(children: _content()),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isLeaving ? null : _chooseAgain,
          child: const Text('Choose another payment'),
        ),
      ],
    );
  }

  List<Widget> _content() {
    final error = _error;
    if (error != null) {
      return [
        Text(error, textAlign: TextAlign.center),
        const SizedBox(height: 14),
        OutlinedButton(onPressed: _prepare, child: const Text('Try again')),
      ];
    }

    return [
      const Text('Total to pay', style: AppTextStyles.body),
      Text(
        formatPrice(widget.total),
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 18),
      ElevatedButton.icon(
        onPressed: _url.isEmpty || _isLeaving ? null : _pay,
        icon: const Icon(Icons.lock_outline, size: 18),
        label: Text(
          _url.isEmpty
              ? 'PLEASE WAIT...'
              : _isWaiting
                  ? 'OPEN PAYMENT PAGE AGAIN'
                  : 'PAY NOW',
        ),
      ),
      const SizedBox(height: 14),
      Text(
        _isWaiting
            ? 'Pay on the page that opened, then come back here. Your order '
                'is confirmed as soon as we receive the payment.'
            : 'UPI, card or net banking, on the safe page of Razorpay.',
        textAlign: TextAlign.center,
        style: AppTextStyles.body,
      ),
      if (_isWaiting) ...[
        const SizedBox(height: 14),
        const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ],
      if (_isTest) ...[
        const SizedBox(height: 12),
        const Text(
          'Test payment: no real money is taken.',
          style: TextStyle(color: Colors.redAccent, fontSize: 13),
        ),
      ],
    ];
  }
}