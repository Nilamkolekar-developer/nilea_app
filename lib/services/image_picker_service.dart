import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class ImagePickerService {
  static final _picker = ImagePicker();

  /// Large enough to crop a part of it. Null if nothing was chosen.
  static Future<Uint8List?> pickOriginal() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 3000,
      maxHeight: 3000,
      imageQuality: 95,
    );
    if (file == null) return null;
    return file.readAsBytes();
  }

  /// Lets the admin choose many photos at once.
  static Future<List<Uint8List>> pickMany({double maxWidth = 1200}) async {
    final files = await _picker.pickMultiImage(
      maxWidth: maxWidth,
      imageQuality: 85,
    );
    return [for (final file in files) await file.readAsBytes()];
  }
}