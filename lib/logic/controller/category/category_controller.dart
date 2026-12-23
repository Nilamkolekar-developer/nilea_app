import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/category_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';
import 'package:jewellery_app/services/photo_editor.dart';
import 'package:jewellery_app/utils/app_urls.dart';
import 'package:jewellery_app/utils/photo_shape.dart';

/// Photos of the page: categories, styles, bridal section and care page.
/// The server keeps them all by name.
class CategoryController extends GetxController {
  static const bridalPhotoCount = 4;

  static String _bridalKey(int index) => 'Bridal Photo ${index + 1}';
  static String _collectionKey(String name) => 'Collection $name';
  static String _careKey(int index) => 'Care Photo ${index + 1}';

  final categories = <CategoryModel>[...DummyDataService.categories].obs;

  /// Name -> photo file name on the server.
  final _photos = <String, String>{}.obs;

  String? collectionPhotoUrl(String name) => _url(_collectionKey(name));

  String? bridalPhotoUrl(int index) => _url(_bridalKey(index));

  String? carePhotoUrl(int index) => _url(_careKey(index));

  String? _url(String key) {
    final image = _photos[key];
    return image == null ? null : ApiUrls.photo(image);
  }

  /// [images] is name -> photo file name.
  void showImages(Map<String, dynamic> images) {
    _photos.assignAll({
      for (final entry in images.entries) entry.key: entry.value as String,
    });
    categories.assignAll([
      for (final c in DummyDataService.categories)
        c.withImage(images[c.name] as String?),
    ]);
  }

  Future<void> pickImage(CategoryModel category) => _changePhoto(
        category.name,
        PhotoShape.category,
        asset: category.dummyPhoto,
      );

  Future<void> pickCollectionPhoto(String name) =>
      _changePhoto(_collectionKey(name), PhotoShape.collection);

  Future<void> pickBridalPhoto(int index, String asset) =>
      _changePhoto(_bridalKey(index), PhotoShape.bridal, asset: asset);

  Future<void> pickCarePhoto(int index, PhotoShape shape, String asset) =>
      _changePhoto(_careKey(index), shape, asset: asset);

  Future<void> _changePhoto(
    String key,
    PhotoShape shape, {
    String? asset,
  }) async {
    final bytes = await PhotoEditor.open(shape, url: _url(key), asset: asset);
    if (bytes == null) return;

    await Get.find<StoreController>().saveChange(() async {
      final image = await ApiService.uploadImage(bytes);
      await ApiService.setCategoryImage(key, image);
    });
  }
}