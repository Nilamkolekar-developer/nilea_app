import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

/// Shows the whole photo with a box over it. Pull the sides or corners of the
/// box to resize it, or drag inside to move it. Returns the part in the box
/// as a JPG.
class PhotoCropper extends StatefulWidget {
  const PhotoCropper({super.key, required this.photo, required this.shape});

  final Uint8List photo;
  final PhotoShape shape;

  @override
  State<PhotoCropper> createState() => _PhotoCropperState();
}

class _PhotoCropperState extends State<PhotoCropper> {
  /// The smallest box, as a part of the photo.
  static const _minSize = 0.1;

  /// Size of the area that reacts to a finger or the mouse.
  static const _handleSize = 36.0;

  static const _whole = Rect.fromLTWH(0, 0, 1, 1);

  /// The four sides and four corners: -1 is left or top, 1 is right or bottom.
  static const _handles = [
    (0, -1),
    (0, 1),
    (-1, 0),
    (1, 0),
    (-1, -1),
    (1, -1),
    (-1, 1),
    (1, 1),
  ];

  ui.Image? _image;
  bool _failed = false;
  bool _saving = false;
  int _turns = 0;

  /// The chosen part. Left, top, right and bottom go from 0 to 1.
  Rect _box = _whole;

  Rect _boxAtStart = _whole;
  Offset _pointerAtStart = Offset.zero;

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.photo);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _image = frame.image;
        _box = _largestBox(frame.image);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Size of the photo in pixels after turning it.
  Size _photoSize(ui.Image image) {
    final width = image.width.toDouble();
    final height = image.height.toDouble();
    return _turns.isOdd ? Size(height, width) : Size(width, height);
  }

  /// Width divided by height of the box, in parts of the photo.
  double _boxRatio(ui.Image image) {
    final photo = _photoSize(image);
    return widget.shape.ratio * photo.height / photo.width;
  }

  Rect _largestBox(ui.Image image) {
    final ratio = _boxRatio(image);
    return Rect.fromCenter(
      center: _whole.center,
      width: min(1, ratio),
      height: min(1, 1 / ratio),
    );
  }

  void _startAgain({int turns = 0}) {
    final image = _image;
    if (image == null || _saving) return;
    setState(() {
      _turns = turns % 4;
      _box = _largestBox(image);
    });
  }

  void _startDrag(DragStartDetails details) {
    _boxAtStart = _box;
    _pointerAtStart = details.globalPosition;
  }

  /// How far the pointer moved, as a part of the photo on the screen.
  Offset _dragged(DragUpdateDetails details, Size view) {
    final moved = details.globalPosition - _pointerAtStart;
    return Offset(moved.dx / view.width, moved.dy / view.height);
  }

  void _moveBox(Offset moved) {
    if (_saving) return;
    final box = _boxAtStart;
    setState(() {
      _box = box.translate(
        moved.dx.clamp(-box.left, max(-box.left, 1 - box.right)),
        moved.dy.clamp(-box.top, max(-box.top, 1 - box.bottom)),
      );
    });
  }

  void _resizeBox(ui.Image image, int x, int y, Offset moved) {
    if (_saving) return;
    setState(() => _box = _resized(x, y, moved, _boxRatio(image)));
  }

  /// Gets larger or smaller but keeps its shape. The opposite side stays.
  Rect _resized(int x, int y, Offset moved, double ratio) {
    final box = _boxAtStart;
    final fromSide = box.width + x * moved.dx;
    final fromTop = (box.height + y * moved.dy) * ratio;
    final wanted = x == 0
        ? fromTop
        : y == 0
            ? fromSide
            : max(fromSide, fromTop);

    final center = box.center;
    final spaceX = switch (x) {
      -1 => box.right,
      1 => 1 - box.left,
      _ => 2 * min(center.dx, 1 - center.dx),
    };
    final spaceY = switch (y) {
      -1 => box.bottom,
      1 => 1 - box.top,
      _ => 2 * min(center.dy, 1 - center.dy),
    };
    final maxWidth = min(spaceX, spaceY * ratio);
    final minWidth = min(maxWidth, _minSize * max(1, ratio));
    final width = wanted.clamp(minWidth, maxWidth).toDouble();
    final height = width / ratio;

    return Rect.fromLTWH(
      switch (x) {
        -1 => box.right - width,
        1 => box.left,
        _ => center.dx - width / 2,
      },
      switch (y) {
        -1 => box.bottom - height,
        1 => box.top,
        _ => center.dy - height / 2,
      },
      width,
      height,
    );
  }

  Future<void> _save() async {
    final image = _image;
    if (image == null || _saving) return;

    setState(() => _saving = true);
    // Lets the screen show the progress before the heavy work starts.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    try {
      final photo = _photoSize(image);
      final part = Size(_box.width * photo.width, _box.height * photo.height);
      // Never larger than the chosen part really is.
      final scale = min(1.0, widget.shape.maxWidth / part.width);
      final width = max(1, (part.width * scale).round());
      final height = max(1, (part.height * scale).round());

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        // Transparent photos get a white background.
        ..drawColor(Colors.white, BlendMode.src)
        ..translate(
          -_box.left * photo.width * scale,
          -_box.top * photo.height * scale,
        );
      _drawPhoto(canvas, image, _turns, photo * scale);
      final picture = recorder.endRecording();
      final result = await picture.toImage(width, height);
      picture.dispose();
      final data = await result.toByteData();
      result.dispose();

      final jpg = img.encodeJpg(
        img.Image.fromBytes(
          width: width,
          height: height,
          bytes: data!.buffer,
          numChannels: 4,
        ),
        quality: 90,
      );
      if (mounted) Navigator.of(context).pop(jpg);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  String get _help {
    if (_failed) {
      return 'This photo cannot be opened. Save it as a JPG and try again.';
    }
    return [
      'Pull a side or a corner to make the box larger or smaller. Drag inside '
          'the box to move it.',
      'The box keeps the shape of its place.',
      if (widget.shape.hasTextOnLeft)
        'The page shows text on the left, so keep the piece on the right.',
    ].join(' ');
  }

  bool _isSmall(ui.Image image) =>
      _box.width * _photoSize(image).width < widget.shape.maxWidth / 3;

  @override
  Widget build(BuildContext context) {
    final image = _image;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Crop your photo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(_help, style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 8),
              if (image != null)
                Flexible(child: _editor(image))
              else if (!_failed)
                const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (image != null && _isSmall(image))
                const Text(
                  'This part is small, so it may look blurred. Make the box '
                  'larger or use a larger photo.',
                  style: TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (image != null) ...[
                    TextButton.icon(
                      onPressed: () => _startAgain(turns: _turns + 1),
                      icon: const Icon(Icons.rotate_90_degrees_cw_outlined),
                      label: const Text('Turn'),
                    ),
                    TextButton.icon(
                      onPressed: _startAgain,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Start again'),
                    ),
                  ],
                  TextButton(
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: image == null || _saving ? null : _save,
                    child: Text(_saving ? 'PLEASE WAIT...' : 'USE PHOTO'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editor(ui.Image image) {
    // Space around the photo, so a handle at its edge is easy to grab.
    const space = _handleSize / 2;

    return LayoutBuilder(
      builder: (_, constraints) {
        final view = applyBoxFit(
          BoxFit.contain,
          _photoSize(image),
          Size(
            max(1, constraints.maxWidth - space * 2),
            max(1, constraints.maxHeight - space * 2),
          ),
        ).destination;
        final box = Rect.fromLTRB(
          space + _box.left * view.width,
          space + _box.top * view.height,
          space + _box.right * view.width,
          space + _box.bottom * view.height,
        );

        return Center(
          heightFactor: 1,
          child: SizedBox(
            width: view.width + space * 2,
            height: view.height + space * 2,
            child: Stack(
              children: [
                Positioned.fill(
                  left: space,
                  top: space,
                  right: space,
                  bottom: space,
                  child: CustomPaint(
                    painter: _CropPainter(image, _turns, _box),
                  ),
                ),
                Positioned.fromRect(
                  rect: box,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.move,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: _startDrag,
                      onPanUpdate: (details) =>
                          _moveBox(_dragged(details, view)),
                    ),
                  ),
                ),
                for (final (x, y) in _handles) _handle(image, box, view, x, y),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _handle(ui.Image image, Rect box, Size view, int x, int y) {
    final point = Offset(
      box.center.dx + x * box.width / 2,
      box.center.dy + y * box.height / 2,
    );
    final area = Rect.fromCenter(
      center: point,
      width: _handleSize,
      height: _handleSize,
    );
    final isCorner = x != 0 && y != 0;
    final cursor = isCorner
        ? (x == y
            ? SystemMouseCursors.resizeUpLeftDownRight
            : SystemMouseCursors.resizeUpRightDownLeft)
        : x == 0
            ? SystemMouseCursors.resizeUpDown
            : SystemMouseCursors.resizeLeftRight;

    return Positioned.fromRect(
      rect: area,
      child: MouseRegion(
        cursor: cursor,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: _startDrag,
          onPanUpdate: (details) =>
              _resizeBox(image, x, y, _dragged(details, view)),
          child: Center(
            child: Container(
              width: isCorner ? 16 : (x == 0 ? 32 : 10),
              height: isCorner ? 16 : (x == 0 ? 10 : 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.gold, width: 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the turned photo so that it fills [size].
void _drawPhoto(Canvas canvas, ui.Image image, int turns, Size size) {
  final scale = size.width / (turns.isOdd ? image.height : image.width);
  canvas
    ..save()
    ..translate(size.width / 2, size.height / 2)
    ..rotate(turns * pi / 2)
    ..scale(scale)
    ..drawImage(
      image,
      Offset(-image.width / 2, -image.height / 2),
      Paint()..filterQuality = FilterQuality.medium,
    )
    ..restore();
}

/// The photo, darker outside the box.
class _CropPainter extends CustomPainter {
  const _CropPainter(this.image, this.turns, this.box);

  final ui.Image image;
  final int turns;
  final Rect box;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    final part = Rect.fromLTRB(
      box.left * size.width,
      box.top * size.height,
      box.right * size.width,
      box.bottom * size.height,
    );

    canvas.drawRect(all, Paint()..color = Colors.white);
    _drawPhoto(canvas, image, turns, size);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(all)
        ..addRect(part),
      Paint()..color = Colors.black54,
    );

    // Lines that help to place the piece in the middle.
    final line = Paint()
      ..color = Colors.white60
      ..strokeWidth = 1;
    for (final third in [1 / 3, 2 / 3]) {
      final x = part.left + part.width * third;
      final y = part.top + part.height * third;
      canvas
        ..drawLine(Offset(x, part.top), Offset(x, part.bottom), line)
        ..drawLine(Offset(part.left, y), Offset(part.right, y), line);
    }
    canvas.drawRect(
      part,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(_CropPainter old) =>
      image != old.image || turns != old.turns || box != old.box;
}