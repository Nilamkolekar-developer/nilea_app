import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/common_widgets/photo_cropper.dart';
import 'package:jewellery_app/services/image_picker_service.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

/// Lets the admin choose a new photo, or crop the photo shown now.
class PhotoEditor {
  /// [url] or [asset] is the photo shown now, if there is one.
  /// A new photo is used as it is. Returns null if the admin cancels.
  static Future<Uint8List?> open(
    PhotoShape shape, {
    String? url,
    String? asset,
  }) async {
    final canAdjust = url != null || asset != null;
    final adjust = canAdjust ? await _askAdjust() : false;
    if (adjust == null) return null;

    try {
      if (!adjust) return await ImagePickerService.pickOriginal();
      return await crop(await _currentPhoto(url, asset), shape);
    } catch (_) {
      AppMessage.error('Photo not opened', 'Please try another photo.');
      return null;
    }
  }

  static Future<Uint8List?> crop(Uint8List photo, PhotoShape shape) =>
      Get.dialog<Uint8List>(
        PhotoCropper(photo: photo, shape: shape),
        barrierDismissible: false,
      );

  /// True to crop the photo shown now, false to choose a new one.
  static Future<bool?> _askAdjust() => Get.dialog<bool>(
        Builder(
          builder: (context) => SimpleDialog(
            title: const Text('Change photo'),
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose a new photo'),
                subtitle: const Text('Used as it is'),
                onTap: () => Navigator.of(context).pop(false),
              ),
              ListTile(
                leading: const Icon(Icons.crop),
                title: const Text('Crop this photo'),
                onTap: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      );

  static Future<Uint8List> _currentPhoto(String? url, String? asset) async {
    if (url != null) {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) throw Exception('Photo not found');
      return response.bodyBytes;
    }
    final data = await rootBundle.load(asset!);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}