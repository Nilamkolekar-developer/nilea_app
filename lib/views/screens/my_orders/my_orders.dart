import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/customer_order_card.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/models/tracked_order_model.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/guest_orders_service.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/views/screens/checkout/order_payment.dart';
import 'package:jewellery_app/views/screens/orders/return_dialog.dart';

/// The customer's own orders, with their status. An order can be cancelled
/// until it is sent and returned for some days after the delivery. The server
/// decides both.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  static const _refreshEvery = Duration(seconds: 30);

  final _auth = Get.find<AuthController>();
  late final Worker _accountWatcher;
  late final Timer _timer;

  /// Null until they are loaded.
  List<TrackedOrder>? _orders;
  String? _error;

  /// Order that is being changed now.
  int? _busyId;

  @override
  void initState() {
    super.initState();
    _accountWatcher = ever(_auth.currentUser, (_) {
      // Orders of the last account must not stay on the screen.
      setState(() => _orders = null);
      _load();
    });
    _timer = Timer.periodic(_refreshEvery, (_) => _load());
    _load();
  }

  @override
  void dispose() {
    _accountWatcher.dispose();
    _timer.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final user = _auth.currentUser.value;
    try {
      final list = await ApiService.getMyOrders(
        user == null ? GuestOrdersService.load() : [],
      );
      // The account may have changed while waiting.
      if (!mounted || _auth.currentUser.value != user) return;
      setState(() {
        _error = null;
        _orders = [
          for (final item in list)
            TrackedOrder.fromJson(item as Map<String, dynamic>),
        ];
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _change(
    TrackedOrder order,
    Future<void> Function() change,
    String done,
  ) async {
    setState(() => _busyId = order.id);
    try {
      await change();
      AppMessage.success('Order ${order.id}', done);
    } on ApiException catch (e) {
      AppMessage.error('Order ${order.id}', e.message);
    }
    await _load();
    if (mounted) setState(() => _busyId = null);
  }

  Future<void> _cancel(TrackedOrder order) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Cancel order ${order.id}?'),
        content: Text(
          order.isPaid
              ? 'We will send your money back.'
              : 'You can order the pieces again later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep it'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('CANCEL ORDER'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await _change(
      order,
      () => ApiService.cancelOrder(order.id, order.key),
      'Your order is cancelled.',
    );
  }

  Future<void> _return(TrackedOrder order) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => ReturnDialog(orderId: order.id),
    );
    if (reason == null || !mounted) return;
    await _change(
      order,
      () => ApiService.returnOrder(order.id, order.key, reason),
      'We have your request and will contact you.',
    );
  }

  Future<void> _pay(TrackedOrder order) async {
    var isOpen = true;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        // Two answers can come together, but there is only one dialog.
        void close() {
          if (isOpen) Navigator.of(dialogContext).pop();
          isOpen = false;
        }

        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: OrderPayment(
                orderId: order.id,
                orderKey: order.key,
                total: order.total,
                onPaid: close,
                onChooseAgain: close,
              ),
            ),
          ),
        );
      },
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final orders = _orders;
    final error = _error;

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
                    'My Orders',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  if (error != null)
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  if (orders == null && error == null)
                    const Center(child: CircularProgressIndicator())
                  else if (orders != null && orders.isEmpty)
                    _NoOrders(isLoggedIn: _auth.isLoggedIn),
                  for (final order in orders ?? <TrackedOrder>[])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: CustomerOrderCard(
                        key: ValueKey(order.id),
                        order: order,
                        actions: _actions(order),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _actions(TrackedOrder order) {
    final isBusy = _busyId != null;
    final returnUntil = order.returnUntil;

    return [
      if (order.isUnpaid)
        ElevatedButton(
          onPressed: isBusy ? null : () => _pay(order),
          child: const Text('PAY NOW'),
        ),
      if (order.canCancel)
        OutlinedButton(
          onPressed: isBusy ? null : () => _cancel(order),
          child: const Text('Cancel order'),
        ),
      if (order.canReturn && returnUntil != null)
        OutlinedButton(
          onPressed: isBusy ? null : () => _return(order),
          child: Text(
            'Return (until ${DateFormat('d MMM').format(returnUntil)})',
          ),
        ),
    ];
  }
}

class _NoOrders extends StatelessWidget {
  const _NoOrders({required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isLoggedIn
              ? 'You have no orders yet.'
              : 'There are no orders from this device. Sign in to see the '
                  'orders of your account, or find one by its number.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            if (!isLoggedIn)
              const ElevatedButton(
                onPressed: openLogin,
                child: Text('SIGN IN'),
              ),
            OutlinedButton(
              onPressed: () => navigateTo(Routes.trackScreen),
              child: const Text('Track by order number'),
            ),
          ],
        ),
      ],
    );
  }
}