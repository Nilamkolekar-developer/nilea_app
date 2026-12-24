import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/page_layout.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/models/delivery_job_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/link_service.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/price_format.dart';

/// Orders of the delivery person who is signed in.
class DeliveriesScreen extends StatefulWidget {
  const DeliveriesScreen({super.key});

  @override
  State<DeliveriesScreen> createState() => _DeliveriesScreenState();
}

class _DeliveriesScreenState extends State<DeliveriesScreen> {
  static const _refreshEvery = Duration(seconds: 30);

  final _auth = Get.find<AuthController>();
  late final Worker _accountWatcher;
  late final Timer _timer;

  /// Null until they are loaded.
  List<DeliveryJob>? _jobs;
  String? _error;

  /// Order that is being changed now.
  int? _busyId;

  @override
  void initState() {
    super.initState();
    _accountWatcher = ever(_auth.currentUser, (_) {
      // Customer details must not stay on the screen after logout.
      setState(() => _jobs = null);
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
    if (!_auth.isDelivery) return;
    final user = _auth.currentUser.value;
    try {
      final list = await ApiService.getDeliveries();
      if (!mounted || _auth.currentUser.value != user) return;
      setState(() {
        _error = null;
        _jobs = [
          for (final item in list)
            DeliveryJob.fromJson(item as Map<String, dynamic>),
        ];
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _finish(DeliveryJob job) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Order ${job.id}'),
        content: Text(
          job.isPickup
              ? 'Did you collect the return from ${job.name}?'
              : job.takesCash
                  ? 'Did you give the packet to ${job.name} and receive '
                      '${formatPrice(job.total)} in cash?'
                  : 'Did you give the packet to ${job.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Not yet'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('YES, DONE'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;

    setState(() => _busyId = job.id);
    try {
      await ApiService.finishDelivery(job.id, job.status);
      AppMessage.success(
        'Order ${job.id}',
        job.isPickup ? 'Marked as picked up.' : 'Marked as delivered.',
      );
    } on ApiException catch (e) {
      AppMessage.error('Order ${job.id}', e.message);
    }
    await _load();
    if (mounted) setState(() => _busyId = null);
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
              constraints: const BoxConstraints(maxWidth: 640),
              child: Obx(
                () => _auth.isDelivery
                    ? _list(context)
                    : const Text(
                        'Sign in with a delivery account to see this page.',
                        style: AppTextStyles.body,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context) {
    final jobs = _jobs;
    final error = _error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'My Deliveries',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            IconButton(
              tooltip: 'Refresh',
              onPressed: _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (error != null)
          Text(error, style: const TextStyle(color: Colors.redAccent)),
        if (jobs == null && error == null)
          const Text('Loading...', style: AppTextStyles.body),
        if (jobs != null && jobs.isEmpty)
          const Text('Nothing to deliver now.', style: AppTextStyles.body),
        for (final job in jobs ?? const <DeliveryJob>[])
          _JobCard(
            key: ValueKey(job.id),
            job: job,
            onDone: _busyId == null ? () => _finish(job) : null,
          ),
      ],
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({super.key, required this.job, required this.onDone});

  static const _red = Color(0xFFC62828);

  final DeliveryJob job;

  /// Null while something is being saved.
  final VoidCallback? onDone;

  String get _when {
    final pickup = job.pickup;
    final expected = job.expected;
    if (job.isPickup) {
      return pickup == null
          ? 'Collect a return'
          : 'Collect a return: '
              '${DateFormat('EEE, d MMM, h:mm a').format(pickup)}';
    }
    return expected == null
        ? 'Deliver'
        : 'Deliver by ${DateFormat('EEE, d MMM').format(expected)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Order ${job.id}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            job.isLate ? '$_when (late)' : _when,
            style: TextStyle(
              color: job.isLate ? _red : null,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SelectableText(
            '${job.name}\n+91 ${job.phone}\n${job.address}',
            style: const TextStyle(height: 1.6),
          ),
          if (job.note.isNotEmpty)
            Text('Note: ${job.note}', style: AppTextStyles.body),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: () => LinkService.callCustomer(job.phone),
                icon: const Icon(Icons.call, size: 18),
                label: const Text('Call'),
              ),
              OutlinedButton.icon(
                onPressed: () => LinkService.mapOf(
                  job.location.isEmpty ? job.address : job.location,
                ),
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Map'),
              ),
            ],
          ),
          const Divider(height: 28, color: AppColors.divider),
          for (final item in job.items) Text(item.title),
          const SizedBox(height: 14),
          if (!job.isPickup) _payment(),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onDone,
            child: Text(job.isPickup ? 'PICKED UP' : 'DELIVERED'),
          ),
        ],
      ),
    );
  }

  Widget _payment() {
    final String text;
    if (job.isPaid) {
      text = 'Already paid. Do not take money.';
    } else if (job.takesCash) {
      text = 'Take ${formatPrice(job.total)} in cash';
    } else {
      text = 'Online payment has not come. Call the shop before you give it.';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: job.isPaid ? const Color(0xFFEAF3EB) : AppColors.goldLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}