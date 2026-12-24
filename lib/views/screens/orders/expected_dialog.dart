import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/logic/controller/order/order_controller.dart';
import 'package:jewellery_app/models/order_model.dart';

/// Changes the delivery date the customer sees, with the reason of a delay.
class ExpectedDialog extends StatefulWidget {
  const ExpectedDialog({super.key, required this.order});

  final OrderModel order;

  @override
  State<ExpectedDialog> createState() => _ExpectedDialogState();
}

class _ExpectedDialogState extends State<ExpectedDialog> {
  late final _note = TextEditingController(text: widget.order.delayNote);
  late DateTime _day = _firstDay;

  /// The current date, but never one that is over.
  DateTime get _firstDay {
    final today = DateUtils.dateOnly(DateTime.now());
    final expected = widget.order.expected;
    return expected == null || expected.isBefore(today) ? today : expected;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );
    if (day != null && mounted) setState(() => _day = day);
  }

  void _save() {
    Get.find<OrderController>()
        .setExpected(widget.order.id, _day, _note.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Delivery of order ${widget.order.id}'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: _choose,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(DateFormat('EEE, d MMM yyyy').format(_day)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _note,
                maxLength: 200,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Reason, if it is late',
                  hintText: 'The courier is late because of heavy rain',
                ),
              ),
              const Text('The customer sees the new date and the reason.'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('SAVE DATE')),
      ],
    );
  }
}