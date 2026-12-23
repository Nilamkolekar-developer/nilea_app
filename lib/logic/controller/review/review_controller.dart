import 'package:get/get.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/store/store_controller.dart';
import 'package:jewellery_app/models/review_model.dart';
import 'package:jewellery_app/services/api_service.dart';

class ReviewController extends GetxController {
  /// Approved reviews, newest first. Everyone sees these.
  final reviews = <ReviewModel>[].obs;

  /// Reviews the admin has not approved yet. Only the admin sees these.
  final waiting = <ReviewModel>[].obs;

  /// Reviews written on this device that are not approved yet.
  /// The customer sees them right away. Kept until the app restarts.
  final mine = <ReviewModel>[].obs;

  final _auth = Get.find<AuthController>();

  @override
  void onInit() {
    super.onInit();
    ever(_auth.currentUser, (_) => loadWaiting());
  }

  double get average => reviews.isEmpty
      ? 0
      : reviews.fold<int>(0, (sum, r) => sum + r.rating) / reviews.length;

  void showReviews(List<dynamic> list) {
    reviews.assignAll(_parse(list));
    mine.removeWhere((m) => reviews.any((r) => _isSame(m, r)));
  }

  Future<void> loadWaiting() async {
    if (!_auth.isAdmin) {
      waiting.clear();
      return;
    }
    try {
      final list = await ApiService.getWaitingReviews();
      if (!_auth.isAdmin) return;
      waiting.assignAll(_parse(list));
      // Drop the ones the admin has approved or deleted.
      mine.removeWhere((m) => !waiting.any((r) => _isSame(m, r)));
    } on ApiException {
      // The next refresh tries again.
    }
  }

  Future<bool> addReview({
    required String name,
    required String city,
    required int rating,
    required String text,
  }) async {
    final sent = await Get.find<StoreController>().saveChange(
      () => ApiService.addReview(
        name: name,
        city: city,
        rating: rating,
        text: text,
      ),
    );
    if (sent) {
      mine.insert(
        0,
        ReviewModel(
          id: 0,
          name: name,
          city: city,
          rating: rating,
          text: text,
          created: DateTime.now(),
        ),
      );
    }
    return sent;
  }

  Future<bool> approve(int id) => Get.find<StoreController>()
      .saveChange(() => ApiService.approveReview(id));

  Future<bool> delete(int id) => Get.find<StoreController>()
      .saveChange(() => ApiService.deleteReview(id));

  bool _isSame(ReviewModel a, ReviewModel b) =>
      a.name == b.name && a.rating == b.rating && a.text == b.text;

  List<ReviewModel> _parse(List<dynamic> list) => [
        for (final item in list)
          ReviewModel.fromJson(item as Map<String, dynamic>),
      ];
}