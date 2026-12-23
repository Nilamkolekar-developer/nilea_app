import 'package:flutter/material.dart';
import 'package:jewellery_app/themes/app_colors.dart';

class AnnouncementBar extends StatelessWidget {
  const AnnouncementBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: const Text(
        'Everyday, office and party jewellery  •  Cash on delivery',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontSize: 12, letterSpacing: 0.5),
      ),
    );
  }
}