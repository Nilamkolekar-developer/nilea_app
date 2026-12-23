import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/hero_slide_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/photo_editor.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

class HeroController extends GetxController {
  static const _defaults = [
    HeroSlide(
      eyebrow: 'EVERYDAY SPARKLE',
      title: 'Rings for Every Mood',
      subtitle: 'Light, stylish and easy on your pocket',
    ),
    HeroSlide(
      eyebrow: 'PARTY WEAR',
      title: 'Made to Be Noticed',
      subtitle: 'Statement pieces for weddings and festivals',
    ),
    HeroSlide(
      eyebrow: '1 GRAM GOLD',
      title: 'The Golden Look',
      subtitle: 'Gold plated pieces for every day',
    ),
  ];

  final slides = <HeroSlide>[..._defaults].obs;
  final currentIndex = 0.obs;
  final pageController = PageController();
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => next());
  }

  void goTo(int index) {
    if (!pageController.hasClients) return;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void next() => goTo((currentIndex.value + 1) % slides.value.length);

  void previous() =>
      goTo((currentIndex.value - 1 + slides.value.length) % slides.value.length);

  void onPageChanged(int index) => currentIndex.value = index;

  Future<void> pickImage(int index) async {
    final bytes = await PhotoEditor.open(
      PhotoShape.hero,
      url: slides[index].imageUrl,
    );
    if (bytes == null) return;

    await Get.find<StoreController>().saveChange(() async {
      final image = await ApiService.uploadImage(bytes);
      await ApiService.setHeroImage(index, image);
    });
  }

  /// [images] is slide number -> photo file name.
  void showImages(Map<String, dynamic> images) {
    slides.assignAll([
      for (var i = 0; i < _defaults.length; i++)
        _defaults[i].withImage(images['$i'] as String?),
    ]);
  }

  @override
  void onClose() {
    _timer?.cancel();
    pageController.dispose();
    super.onClose();
  }
}