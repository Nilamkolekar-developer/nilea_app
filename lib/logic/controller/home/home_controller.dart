import 'package:get/get.dart';
import 'package:jewellery_app/models/category_model.dart';
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/services/dummy_data_service.dart';

class HomeController extends GetxController {
  final List<CategoryModel> categories = DummyDataService.categories;
  final List<ProductModel> featured = DummyDataService.products.take(4).toList();
}
