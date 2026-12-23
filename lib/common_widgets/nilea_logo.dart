import 'package:flutter/material.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';

class NileaLogo extends StatelessWidget {
  const NileaLogo({super.key, this.size = 32, this.reversed = false})
      : isCompact = false;

  const NileaLogo.compact({super.key, this.size = 20, this.reversed = false})
      : isCompact = true;

  final double size;
  final bool reversed;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final textColor = reversed ? AppColors.gold : AppColors.primary;

    final diamond = CustomPaint(
      size: Size.square(size * (isCompact ? 0.6 : 1)),
      painter: const _DiamondPainter(AppColors.gold),
    );

    final wordmark = Text(
      'NILEA',
      style: AppTextStyles.logo(
        size: size * (isCompact ? 0.8 : 1),
        color: textColor,
      ),
    );

    if (isCompact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [diamond, SizedBox(width: size * 0.5), wordmark],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        diamond,
        SizedBox(height: size * 0.25),
        wordmark,
        SizedBox(height: size * 0.2),
        Container(width: size * 2, height: 1, color: AppColors.gold),
      ],
    );
  }
}

class _DiamondPainter extends CustomPainter {
  const _DiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DiamondPainter oldDelegate) =>
      oldDelegate.color != color;
}
