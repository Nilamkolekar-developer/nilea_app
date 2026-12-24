import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/models/tracked_order_model.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/price_format.dart';

/// One order as its customer sees it: status, courier and pieces.
class CustomerOrderCard extends StatelessWidget {
  const CustomerOrderCard({
    super.key,
    required this.order,
    this.actions = const [],
  });

  final TrackedOrder order;

  /// Buttons at the bottom, such as cancel or return.
  final List<Widget> actions;

  String get _label {
    if (order.isPaid) return 'Paid';
    if (order.isCancelled || order.isWithCustomer) return 'Total';
    return order.isOnline ? 'To pay online' : 'Pay in cash when you receive it';
  }

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontWeight: FontWeight.w600);
    final isWide = MediaQuery.of(context).size.width >=
        AppConstants.tabletBreakpoint;
    final message = _message;

    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order ${order.id}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              _StatusLabel(order.status),
            ],
          ),
          const SizedBox(height: 20),
          _OrderDates(order),
          if (message != null)
            Text(message, style: const TextStyle(height: 1.5)),
          if (order.isReturn) ...[
            const SizedBox(height: 20),
            _Steps(
              order: order,
              steps: TrackedOrder.returnSteps,
              isWide: isWide,
            ),
          ] else if (message == null)
            _Steps(order: order, steps: TrackedOrder.steps, isWide: isWide),
          if (order.courier.isNotEmpty || order.tracking.isNotEmpty) ...[
            const SizedBox(height: 24),
            _courier(),
          ],
          const Divider(height: 40, color: AppColors.divider),
          for (final item in order.items)
            _line(item.title, item.price * item.quantity),
          if (order.discount > 0)
            _line('Coupon ${order.coupon}', -order.discount),
          if (order.delivery > 0) _line('Delivery', order.delivery),
          if (order.platformFee > 0) _line('Platform fee', order.platformFee),
          _line(_label, order.total, bold),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 12, runSpacing: 12, children: actions),
          ],
        ],
      ),
    );
  }

  /// Shown in place of the steps when the order is not on its way.
  String? get _message {
    final refund = order.isRefunded
        ? 'We have sent your money back.'
        : 'We will send your money back.';

    return switch (order.status) {
      'Unpaid' => 'This order is not confirmed, because we have not received '
          'the payment.',
      'Cancelled' => order.isPaid || order.isRefunded
          ? 'This order is cancelled. $refund'
          : 'This order is cancelled.',
      'Return requested' => 'You asked to return this order. We will tell you '
          'when we collect it.',
      'Pickup planned' => 'Please keep the piece ready in its box.',
      'Picked up' => 'Your return is on its way to us.',
      'Return declined' => 'We could not accept this return. Please message '
          'us if you have a question.',
      'Returned' => 'We have received your return. $refund',
      _ => null,
    };
  }

  Widget _courier() {
    final sentWith = [
      if (order.courier.isNotEmpty) order.courier,
      if (order.tracking.isNotEmpty) order.tracking,
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SelectableText('Sent with $sentWith'),
          if (order.trackingUrl.isNotEmpty)
            OutlinedButton(
              onPressed: () => LinkService.website(order.trackingUrl),
              child: const Text('See on their website'),
            ),
        ],
      ),
    );
  }

  Widget _line(String text, int amount, [TextStyle? style]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(text, style: style)),
          const SizedBox(width: 12),
          Text(formatPrice(amount), style: style),
        ],
      ),
    );
  }
}

String _dayAndTime(DateTime time) =>
    DateFormat('EEE, d MMM, h:mm a').format(time);

/// When the order arrives or arrived, when a return is collected, and if
/// something is late.
class _OrderDates extends StatelessWidget {
  const _OrderDates(this.order);

  static const _late = Color(0xFFC62828);

  final TrackedOrder order;

  static String _day(DateTime day) => DateFormat('EEE, d MMM').format(day);

  @override
  Widget build(BuildContext context) {
    final delivered = order.times['Delivered'];
    final pickup = order.pickup;
    final expected = order.expected;
    final lines = <Widget>[];

    if (order.isWithCustomer) {
      if (delivered != null) {
        lines.add(
          _line(Icons.check_circle_outline, 'Delivered', _dayAndTime(delivered)),
        );
      }
      if (order.isReturn && pickup != null) {
        lines.add(_line(Icons.event, 'Pickup', _dayAndTime(pickup)));
        if (order.isLate) {
          lines.add(
            _delay('Sorry, the pickup is late. We will tell you a new time.'),
          );
        }
      }
    } else if (expected != null && !order.isCancelled && !order.isUnpaid) {
      lines.add(
        _line(
          Icons.local_shipping_outlined,
          'Expected delivery',
          _day(expected),
        ),
      );
      if (order.isLate) {
        lines.add(
          _delay('Sorry, your order is late. We will tell you a new date.'),
        );
      } else if (order.isMovedLater) {
        lines.add(
          _delay('Delayed. The first date was ${_day(order.firstExpected!)}.'),
        );
      }
    }
    if (lines.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: lines,
      ),
    );
  }

  Widget _line(IconData icon, String label, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label: ',
                children: [
                  TextSpan(
                    text: time,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// With the reason of the shop, if there is one.
  Widget _delay(String text) {
    final note = order.isWithCustomer ? '' : order.delayNote;
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _late.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        note.isEmpty ? text : '$text\nReason: $note',
        style: const TextStyle(color: _late, height: 1.5),
      ),
    );
  }
}

/// The steps of an order or a return, joined by a line.
class _Steps extends StatelessWidget {
  const _Steps({
    required this.order,
    required this.steps,
    required this.isWide,
  });

  static const _waiting = Color(0xFFE0D9C4);

  final TrackedOrder order;

  /// Status -> name.
  final Map<String, String> steps;
  final bool isWide;

  List<String> get _names => steps.values.toList();

  /// The last step that is done. An old "Confirmed" order is at the first.
  int get _current {
    final index = steps.keys.toList().indexOf(order.status);
    return index < 0 ? 0 : index;
  }

  String _time(int index) {
    if (index > _current) return '';
    final status = steps.keys.elementAt(index);
    final time =
        order.times[status] ?? (status == 'New' ? order.created : null);
    return time == null ? '' : DateFormat('d MMM, h:mm a').format(time);
  }

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _names.length; i++)
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      _line(i > 0, i <= _current),
                      _circle(i),
                      _line(i < _names.length - 1, i < _current),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _words(i, TextAlign.center),
                ],
              ),
            ),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < _names.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    _circle(i),
                    if (i < _names.length - 1)
                      Expanded(
                        child: Container(
                          width: 3,
                          constraints: const BoxConstraints(minHeight: 28),
                          color: i < _current ? AppColors.gold : _waiting,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 12),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: _words(i, TextAlign.start),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _line(bool isVisible, bool isDone) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        color: !isVisible
            ? Colors.transparent
            : isDone
                ? AppColors.gold
                : _waiting,
      ),
    );
  }

  Widget _circle(int index) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: index > _current
          ? _waiting
          : index == _current
              ? AppColors.primary
              : AppColors.gold,
      child: index > _current
          ? null
          : const Icon(Icons.check, size: 18, color: Colors.white),
    );
  }

  Widget _words(int index, TextAlign align) {
    final time = _time(index);
    return Column(
      crossAxisAlignment: align == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          _names[index],
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: index > _current ? AppColors.textMuted : AppColors.primary,
          ),
        ),
        if (time.isNotEmpty) Text(time, style: AppTextStyles.caption),
      ],
    );
  }
}

/// The status in a coloured label.
class _StatusLabel extends StatelessWidget {
  const _StatusLabel(this.status);

  final String status;

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (status) {
      'Unpaid' => ('Not paid', const Color(0xFFC62828)),
      'New' => ('Confirmed', const Color(0xFF2E7D32)),
      'Delivered' => (status, const Color(0xFF2E7D32)),
      'Cancelled' || 'Return declined' => (status, const Color(0xFFC62828)),
      'Return requested' ||
      'Pickup planned' ||
      'Picked up' ||
      'Returned' =>
        (status, const Color(0xFF8A6116)),
      _ => (status, AppColors.primary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}