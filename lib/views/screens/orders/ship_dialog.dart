import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/order/order_controller.dart';
import 'package:jewellery_app/models/order_model.dart';

/// Asks who takes the packet, then marks the order as shipped. The customer
/// sees these details on the tracking page.
class ShipDialog extends StatefulWidget {
  const ShipDialog({super.key, required this.order});

  final OrderModel order;

  @override
  State<ShipDialog> createState() => _ShipDialogState();
}

class _ShipDialogState extends State<ShipDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _courier = TextEditingController(text: widget.order.courier);
  late final _tracking = TextEditingController(text: widget.order.tracking);
  late final _url = TextEditingController(text: widget.order.trackingUrl);

  @override
  void dispose() {
    _courier.dispose();
    _tracking.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Get.find<OrderController>().setStatus(
      widget.order.id,
      'Shipped',
      courier: _courier.text.trim(),
      tracking: _tracking.text.trim(),
      trackingUrl: _url.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Send order ${widget.order.id}'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'The customer sees this on the Track My Order page. If you '
                  'deliver it yourself, leave all of it empty.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _courier,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Courier, such as India Post',
                  ),
                ),
                TextFormField(
                  controller: _tracking,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Tracking number',
                  ),
                ),
                TextFormField(
                  controller: _url,
                  maxLength: 300,
                  validator: (text) {
                    final url = text?.trim() ?? '';
                    return url.isEmpty ||
                            RegExp(r'^https?://\S+$').hasMatch(url)
                        ? null
                        : 'Start with https:// or leave it empty';
                  },
                  decoration: const InputDecoration(
                    labelText: 'Link to their tracking page (optional)',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('MARK AS SHIPPED')),
      ],
    );
  }
}