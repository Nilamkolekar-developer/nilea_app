import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jewellery_app/common_widgets/review_form.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/review/review_controller.dart';
import 'package:jewellery_app/models/review_model.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';

/// Customer reviews on the home page. The admin can also approve and delete.
class CustomerReviews extends StatelessWidget {
  const CustomerReviews({super.key});

  static const _maxShown = 10;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<ReviewController>();
    final auth = Get.find<AuthController>();

    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF9F2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 56),
      child: Obx(() {
        final isAdmin = auth.isAdmin;
        final waiting = store.waiting.toList();
        final mine = store.mine.toList();
        final reviews = store.reviews.toList();
        // Customers see the newest ones. The admin sees all, to manage them.
        final shown = isAdmin ? reviews : reviews.take(_maxShown);
        // Reviews waiting for approval come first.
        final slides = [
          for (final r in isAdmin ? waiting : mine)
            _Slide(review: r, isWaiting: true),
          for (final r in shown) _Slide(review: r, isWaiting: false),
        ];

        return Column(
          children: [
            Text(
              'What Our Customers Say',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            if (reviews.isEmpty && mine.isEmpty && waiting.isEmpty)
              const Text(
                'No reviews yet. Be the first to share your experience.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              )
            else if (reviews.isNotEmpty)
              Text(
                '${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}'
                ' with ${store.average.toStringAsFixed(1)} average rating',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(fontSize: 16),
              ),
            if (isAdmin && waiting.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                '${waiting.length} waiting for your approval',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            if (slides.isNotEmpty) ...[
              const SizedBox(height: 24),
              _ReviewSlider(slides: slides, isAdmin: isAdmin),
            ],
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => showReviewForm(context),
              icon: const Icon(Icons.rate_review_outlined, size: 18),
              label: const Text('Write a review'),
            ),
          ],
        );
      }),
    );
  }
}

class _Slide {
  const _Slide({required this.review, required this.isWaiting});

  final ReviewModel review;
  final bool isWaiting;

  bool isSame(_Slide other) =>
      review.id == other.review.id &&
      review.text == other.review.text &&
      isWaiting == other.isWaiting;
}

/// Shows a row of review cards that moves one card at a time.
class _ReviewSlider extends StatefulWidget {
  const _ReviewSlider({required this.slides, required this.isAdmin});

  final List<_Slide> slides;
  final bool isAdmin;

  @override
  State<_ReviewSlider> createState() => _ReviewSliderState();
}

class _ReviewSliderState extends State<_ReviewSlider> {
  static const _minCardWidth = 300.0;
  static const _maxCardWidth = 420.0;
  static const _maxPerView = 4;
  static const _wideWidth = 700.0;
  static const _arrowSpace = 56.0;

  PageController _pages = PageController();
  Timer? _timer;
  int _perView = 1;
  int _current = 0;
  bool _hovering = false;

  int get _count => widget.slides.length;

  /// The last position, where the final card is at the right edge.
  int get _lastIndex => _count > _perView ? _count - _perView : 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(_ReviewSlider old) {
    super.didUpdateWidget(old);
    final changed = old.slides.length != _count ||
        List.generate(_count, (i) => i)
            .any((i) => !widget.slides[i].isSame(old.slides[i]));
    if (!changed) return;

    // Start again from the first one, so a new review is seen right away.
    _current = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.hasClients) _pages.jumpToPage(0);
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  /// Does not move by itself for the admin, who needs time to use the buttons.
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_hovering && !widget.isAdmin) _goTo(_current + 1);
    });
  }

  void _goTo(int index) {
    if (!_pages.hasClients || _lastIndex == 0) return;
    _pages.animateToPage(
      index % (_lastIndex + 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  /// The number of cards in view needs its own controller.
  void _setPerView(int perView) {
    if (perView == _perView) return;
    final old = _pages;
    _perView = perView;
    _current = _current.clamp(0, _lastIndex);
    _pages = PageController(
      viewportFraction: 1 / perView,
      initialPage: _current,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _hovering = true,
      onExit: (_) => _hovering = false,
      child: LayoutBuilder(
        builder: (_, constraints) {
          final isWide = constraints.maxWidth >= _wideWidth;
          final width = constraints.maxWidth - (isWide ? _arrowSpace * 2 : 0);
          _setPerView((width ~/ _minCardWidth).clamp(1, _maxPerView));

          final canMove = _count > _perView;
          final cards = SizedBox(
            width: width,
            height: widget.isAdmin ? 420 : 380,
            child: canMove ? _movingCards() : _fewCards(),
          );
          final previous = _ArrowButton(
            icon: Icons.chevron_left,
            tooltip: 'Previous reviews',
            onPressed: () => _goTo(_current - 1),
          );
          final next = _ArrowButton(
            icon: Icons.chevron_right,
            tooltip: 'Next reviews',
            onPressed: () => _goTo(_current + 1),
          );

          if (!canMove) return Center(child: cards);
          if (isWide) {
            return Row(
              children: [
                SizedBox(width: _arrowSpace, child: Center(child: previous)),
                cards,
                SizedBox(width: _arrowSpace, child: Center(child: next)),
              ],
            );
          }
          return Column(
            children: [
              cards,
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  previous,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('${_current + 1} / ${_lastIndex + 1}'),
                  ),
                  next,
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _movingCards() {
    return PageView.builder(
      key: ValueKey(_perView),
      controller: _pages,
      padEnds: false,
      itemCount: _count,
      onPageChanged: (index) {
        setState(() => _current = index.clamp(0, _lastIndex));
        _startTimer();
      },
      itemBuilder: (_, index) => _card(widget.slides[index]),
    );
  }

  /// All cards fit, so they are centred and do not move.
  Widget _fewCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final slide in widget.slides)
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxCardWidth),
              child: _card(slide),
            ),
          ),
      ],
    );
  }

  Widget _card(_Slide slide) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: _ReviewCard(
        review: slide.review,
        isWaiting: slide.isWaiting,
        isAdmin: widget.isAdmin,
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: AppColors.primary),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        elevation: 3,
        shadowColor: Colors.black45,
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.isAdmin,
    required this.isWaiting,
  });

  final ReviewModel review;
  final bool isAdmin;
  final bool isWaiting;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<ReviewController>();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: isWaiting ? Border.all(color: AppColors.gold) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isWaiting) ...[
            _WaitingLabel(isAdmin: isAdmin),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              _Stars(rating: review.rating),
              const Spacer(),
              Text(
                DateFormat('MMM yyyy').format(review.created).toUpperCase(),
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Long reviews scroll inside the card.
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                review.text,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
            ),
          ),
          const Divider(height: 28, color: AppColors.divider),
          _Customer(review: review),
          if (isAdmin) ...[
            const SizedBox(height: 8),
            Wrap(
              children: [
                if (isWaiting)
                  TextButton.icon(
                    onPressed: () => store.approve(review.id),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Approve'),
                  ),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context, store),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                  label: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ReviewController store,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete review?'),
        content: Text('The review by ${review.name} will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) await store.delete(review.id);
  }
}

class _WaitingLabel extends StatelessWidget {
  const _WaitingLabel({required this.isAdmin});

  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.schedule, size: 16, color: AppColors.textDark),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            isAdmin ? 'New review' : 'Your review  •  Waiting for approval',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// First letter, name and city of the customer.
class _Customer extends StatelessWidget {
  const _Customer({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.headlineMedium;

    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.goldLight,
          child: Text(
            review.name.characters.first.toUpperCase(),
            style: titleStyle?.copyWith(fontSize: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                review.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle?.copyWith(fontSize: 16),
              ),
              if (review.city.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  review.city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$rating out of 5 stars',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= rating ? Icons.star : Icons.star_border,
              size: 18,
              color: AppColors.gold,
            ),
        ],
      ),
    );
  }
}