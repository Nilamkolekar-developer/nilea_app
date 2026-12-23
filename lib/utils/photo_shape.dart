/// The crop frame for each place in the app.
/// [ratio] is width divided by height. [maxWidth] is the saved size in pixels.
enum PhotoShape {
  product(1, 1200),
  category(1.2, 1200),
  collection(1.6, 1200),
  hero(3.2, 1920),
  bridal(0.72, 1000),
  careTop(0.9, 1200),
  careRow(0.9, 1200),
  styleCard(1, 1200);

  const PhotoShape(this.ratio, this.maxWidth);

  final double ratio;
  final int maxWidth;

  /// The page shows text over the left side of this photo.
  bool get hasTextOnLeft => this == hero;
}