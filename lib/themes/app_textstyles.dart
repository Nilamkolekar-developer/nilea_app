import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static TextStyle logo({double size = 22, Color color = AppColors.gold}) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: size * 0.25,
      );

  static const TextStyle body = TextStyle(
    color: AppColors.textMuted,
    fontSize: 14,
    height: 1.6,
  );

  static const TextStyle caption = TextStyle(
    color: AppColors.textMuted,
    fontSize: 12,
  );
}
