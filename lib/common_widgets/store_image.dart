import 'package:flutter/material.dart';

/// Shows a photo from the server, or [fallback] if there is none.
class StoreImage extends StatelessWidget {
  const StoreImage({
    super.key,
    required this.url,
    required this.fallback,
    this.alignment = Alignment.center,
    this.wholeOnRight = false,
  });

  final String? url;
  final Widget fallback;

  /// The part to keep when the photo does not fit exactly.
  final Alignment alignment;

  /// Shows the whole photo on the right side of a wide space. Only a photo
  /// that is wider than the space is cut.
  final bool wholeOnRight;

  @override
  Widget build(BuildContext context) {
    final photoUrl = url;
    if (photoUrl == null) return fallback;

    final image = Image.network(
      photoUrl,
      fit: BoxFit.cover,
      alignment: alignment,
      gaplessPlayback: true,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const Center(
              heightFactor: 1,
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
      errorBuilder: (_, __, ___) => fallback,
    );
    if (!wholeOnRight) return image;

    // Full height, and only as wide as the photo needs.
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(height: double.infinity, child: image),
    );
  }
}