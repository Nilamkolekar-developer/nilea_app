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

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final isNew = order.status == 'New';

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
                  for (final status in OrderModel.statuses)
                    DropdownMenuItem(value: status, child: Text(status)),
                ],
                onChanged: (status) {
                  if (status == null || status == order.status) return;
                  Get.find<OrderController>().setStatus(order.id, status);
                },
              ),
            ],
          ),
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
          if (order.delivery > 0)
            Row(
              children: [
                const Expanded(child: Text('Delivery')),
                Text(formatPrice(order.delivery)),
              ],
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
                onSelected: (paid) =>
                    Get.find<OrderController>().setPaid(order.id, paid),
              ),
            ],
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