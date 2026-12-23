import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/logic/controller/review/review_controller.dart';
import 'package:jewellery_app/themes/app_colors.dart';

Future<void> showReviewForm(BuildContext context) async {
  final sent = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const ReviewForm(),
  );
  if (sent == true) {
    AppMessage.success(
      'Thank you for your review!',
      'Other customers will see it once the store approves it.',
    );
  }
}

class ReviewForm extends StatefulWidget {
  const ReviewForm({super.key});

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _text = TextEditingController();
  int _rating = 5;
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_formKey.currentState!.validate()) return;

    setState(() => _sending = true);
    final sent = await Get.find<ReviewController>().addReview(
      name: _name.text.trim(),
      city: _city.text.trim(),
      rating: _rating,
      text: _text.text.trim(),
    );
    if (!mounted) return;

    if (sent) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _sending = false);
    }
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Write a review'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final star = i + 1;
                    return IconButton(
                      tooltip: '$star out of 5',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _rating = star),
                      icon: Icon(
                        star <= _rating ? Icons.star : Icons.star_border,
                        color: AppColors.gold,
                        size: 32,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  validator: _required,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Your name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _city,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'City (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _text,
                  validator: _required,
                  maxLength: 500,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Your review',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _sending ? null : _send,
          child: Text(_sending ? 'Sending...' : 'Send review'),
        ),
      ],
    );
  }
}