import 'package:flutter/material.dart';
import 'package:jewellery_app/utils/return_rules.dart';

/// Asks why the customer returns an order. Closes with the reason, or null.
class ReturnDialog extends StatefulWidget {
  const ReturnDialog({super.key, required this.orderId});

  final int orderId;

  @override
  State<ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<ReturnDialog> {
  static const _other = 'Something else';

  /// The shop's own rules, or these until they are written.
  static final _reasons = [
    if (ReturnRules.accepted.isNotEmpty)
      ...ReturnRules.accepted
    else ...[
      'It is damaged or broken',
      'I got the wrong piece',
      'The size does not fit',
    ],
    _other,
  ];

  final _formKey = GlobalKey<FormState>();
  final _details = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    final details = _details.text.trim();
    Navigator.of(context).pop(
      details.isEmpty ? _reason : '$_reason: $details',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Return order ${widget.orderId}'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Reason'),
                  items: [
                    for (final reason in _reasons)
                      DropdownMenuItem(value: reason, child: Text(reason)),
                  ],
                  onChanged: (reason) => _reason = reason,
                  validator: (reason) =>
                      reason == null ? 'Please choose a reason' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _details,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    labelText: 'What is wrong?',
                  ),
                  validator: (text) =>
                      _reason == _other && (text ?? '').trim().isEmpty
                          ? 'Please tell us what is wrong'
                          : null,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please keep the piece unused and in its box. We will '
                  'contact you before you send it.',
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(onPressed: _send, child: const Text('ASK FOR RETURN')),
      ],
    );
  }
}