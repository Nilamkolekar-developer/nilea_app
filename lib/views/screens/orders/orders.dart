import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/common_widgets/app_header.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/order/order_controller.dart';
import 'package:jewellery_app/models/order_model.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/price_format.dart';
import 'package:jewellery_app/views/screens/orders/coupons_dialog.dart';
import 'package:jewellery_app/views/screens/orders/expected_dialog.dart';
import 'package:jewellery_app/views/screens/orders/ship_dialog.dart';

/// Customer orders, for the admin only.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _orders = Get.find<OrderController>();
  final _auth = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _orders.loadOrders());
  }

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      showAnnouncement: false,
      showFooter: false,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Obx(
                () => _auth.isAdmin ? _list(context) : const _SignInFirst(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context) {
    final orders = _orders.orders.toList();
    final loading = _orders.isLoading.value;
    final error = _orders.loadError.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Orders',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const CouponsDialog(),
              ),
              icon: const Icon(Icons.local_offer_outlined, size: 18),
              label: const Text('Coupons'),
            ),
            IconButton(
              tooltip: 'Refresh',
              onPressed: loading ? null : _orders.loadOrders,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (error != null)
          Text(error, style: const TextStyle(color: Colors.redAccent))
        else if (orders.isEmpty)
          Text(
            loading ? 'Loading...' : 'No orders yet.',
            style: AppTextStyles.body,
          ),
        for (final order in orders)
          _OrderCard(key: ValueKey(order.id), order: order),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({super.key, required this.order});

  static const _late = Color(0xFFC62828);

  final OrderModel order;

  /// Asks for the day and then the time.
  Future<void> _planPickup(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final old = order.pickup;
    final day = await showDatePicker(
      context: context,
      helpText: 'Day of the pickup',
      initialDate: old == null || old.isBefore(today) ? today : old,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      helpText: 'Time of the pickup',
      initialTime: old == null
          ? const TimeOfDay(hour: 11, minute: 0)
          : TimeOfDay.fromDateTime(old),
    );
    if (time == null) return;
    await Get.find<OrderController>().setStatus(
      order.id,
      OrderModel.pickupPlanned,
      pickup: DateTime(day.year, day.month, day.day, time.hour, time.minute),
    );
  }

  /// Gives the order to someone of the team. Hidden without delivery people.
  Widget _riderChoice() {
    if (!order.isOpen && order.status != OrderModel.pickupPlanned) {
      return const SizedBox.shrink();
    }
    final controller = Get.find<OrderController>();

    return Obx(() {
      final riders = Map<int, String>.of(controller.riders);
      if (riders.isEmpty) return const SizedBox.shrink();

      return Row(
        children: [
          const Text('Delivery person:'),
          const SizedBox(width: 12),
          DropdownButton<int>(
            // Someone who left the team is not in the list.
            value: riders.containsKey(order.rider) ? order.rider : 0,
            items: [
              const DropdownMenuItem(value: 0, child: Text('Nobody')),
              for (final rider in riders.entries)
                DropdownMenuItem(value: rider.key, child: Text(rider.value)),
            ],
            onChanged: (rider) {
              if (rider != null && rider != order.rider) {
                controller.setRider(order.id, rider);
              }
            },
          ),
        ],
      );
    });
  }

  /// Expected delivery or pickup, with a button to change it.
  List<Widget> _dates(BuildContext context) {
    final expected = order.expected;
    final pickup = order.pickup;
    final String text;
    final VoidCallback change;

    if (order.isOpen) {
      text = expected == null
          ? 'No delivery date'
          : 'Deliver by ${DateFormat('EEE, d MMM').format(expected)}';
      change = () => showDialog<void>(
            context: context,
            builder: (_) => ExpectedDialog(order: order),
          );
    } else if (order.status == OrderModel.pickupPlanned && pickup != null) {
      text = 'Pickup ${DateFormat('EEE, d MMM, h:mm a').format(pickup)}';
      change = () => _planPickup(context);
    } else {
      return const [];
    }

    return [
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            order.isLate ? '$text (late)' : text,
            style: TextStyle(
              color: order.isLate ? _late : null,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextButton(onPressed: change, child: const Text('Change')),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isNew = order.needsAdmin;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isNew ? AppColors.gold : AppColors.divider,
          width: isNew ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order ${order.id}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      DateFormat('d MMM yyyy, h:mm a').format(order.created),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              DropdownButton<String>(
                value: order.status,
                items: [
                  for (final status in order.choices)
                    DropdownMenuItem(value: status, child: Text(status)),
                ],
                onChanged: (status) {
                  if (status == null) return;
                  if (status == 'Shipped') {
                    showDialog<void>(
                      context: context,
                      builder: (_) => ShipDialog(order: order),
                    );
                    return;
                  }
                  if (status == OrderModel.pickupPlanned) {
                    _planPickup(context);
                    return;
                  }
                  if (status == order.status) return;
                  Get.find<OrderController>().setStatus(order.id, status);
                },
              ),
            ],
          ),
          if (order.reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            SelectableText(
              order.status != 'Cancelled'
                  ? 'Reason for the return: ${order.reason}'
                  : order.reason,
              style: const TextStyle(
                color: _late,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          ..._dates(context),
          _riderChoice(),
          const Divider(height: 28, color: AppColors.divider),
          SelectableText(
            '${order.name}\n+91 ${order.phone}\n${order.address}',
            style: const TextStyle(height: 1.6),
          ),
          if (order.location.isNotEmpty) ...[
            const SizedBox(height: 8),
            SelectableText(
              'Map: ${order.mapLink}',
              style: AppTextStyles.body,
            ),
          ],
          if (order.courier.isNotEmpty || order.tracking.isNotEmpty) ...[
            const SizedBox(height: 8),
            SelectableText(
              'Sent with: ${order.courier} ${order.tracking}',
              style: AppTextStyles.body,
            ),
          ],
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            SelectableText('Note: ${order.note}', style: AppTextStyles.body),
          ],
          const Divider(height: 28, color: AppColors.divider),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(item.title)),
                  const SizedBox(width: 12),
                  Text(formatPrice(item.price * item.quantity)),
                ],
              ),
            ),
          for (final (name, amount) in [
            ('Coupon ${order.coupon}', -order.discount),
            ('Delivery', order.delivery),
            ('Platform fee', order.platformFee),
          ])
            if (amount != 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(name)),
                    Text(formatPrice(amount)),
                  ],
                ),
              ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                formatPrice(order.total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                order.isOnline ? 'Online payment' : 'Cash on delivery',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              FilterChip(
                label: Text(order.isPaid ? 'Paid' : 'Not paid'),
                selected: order.isPaid,
                // A payment through Razorpay cannot be changed by hand.
                onSelected: order.paymentId.isEmpty
                    ? (paid) =>
                        Get.find<OrderController>().setPaid(order.id, paid)
                    : null,
              ),
              if (order.needsRefund)
                FilterChip(
                  label: Text(
                    order.isRefunded ? 'Money sent back' : 'Send money back',
                  ),
                  selected: order.isRefunded,
                  onSelected: (sent) =>
                      Get.find<OrderController>().setRefunded(order.id, sent),
                ),
            ],
          ),
          if (order.paymentId.isNotEmpty)
            SelectableText(
              'Razorpay payment: ${order.paymentId}',
              style: AppTextStyles.body,
            )
          else if (order.paymentUrl.isNotEmpty &&
              !order.isPaid &&
              order.status != 'Cancelled')
            SelectableText(
              'Payment page for the customer: ${order.paymentUrl}',
              style: AppTextStyles.body,
            ),
        ],
      ),
    );
  }
}

class _SignInFirst extends StatelessWidget {
  const _SignInFirst();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          Text('Sign in as admin to see orders.', style: AppTextStyles.body),
          SizedBox(height: 20),
          ElevatedButton(onPressed: openLogin, child: Text('SIGN IN')),
        ],
      ),
    );
  }
}